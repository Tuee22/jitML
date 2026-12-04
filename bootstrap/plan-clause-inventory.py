#!/usr/bin/env python3
"""Extract list clauses from one retained sprint for independent review.

This is a source inventory, not a semantic completeness or acceptance verdict.
It emits the exact source and section hashes plus normalized clause text/hash.
An optional structural review comparison reads assignment IDs but does not
judge their meaning or write an evidence record.
"""

import argparse
import hashlib
import json
import re
from pathlib import Path


HEADING = re.compile(r"^(#{2,3})\s+(.+?)\s*$")
FENCE = re.compile(r"^ {0,3}(`{3,}|~{3,})(.*)$")
ITEM = re.compile(r"^(?:-\s+|[0-9]+[.)]\s+)")
SECTIONS = ("Deliverables", "Validation", "Remaining Work")


def inventory(data, sprint, historical=False):
    """Return literal top-level list items from one unambiguous sprint block."""
    if not re.fullmatch(r"[0-9]+\.[0-9]+", sprint):
        raise ValueError("invalid sprint identity")
    content = data.decode("utf-8")
    target = ("Historical Sprint " if historical else "Sprint ") + sprint + ":"
    found = 0
    in_sprint = False
    section = None
    seen_sections = set()
    clauses = []
    section_spans = []
    section_lines = []
    section_start = None
    current = None
    current_line = None
    fence = None

    def flush():
        nonlocal current, current_line
        if current is not None:
            text = "\n".join(current).rstrip()
            clauses.append(
                {
                    "section": section,
                    "line": current_line,
                    "text_sha256": hashlib.sha256(text.encode("utf-8")).hexdigest(),
                    "text": text,
                }
            )
            current = None
            current_line = None

    def flush_section(end_line):
        nonlocal section_start, section_lines
        if section_start is not None:
            section_spans.append(
                {
                    "section": section,
                    "first_line": section_start,
                    "last_line": end_line,
                    "sha256": hashlib.sha256("".join(section_lines).encode("utf-8")).hexdigest(),
                }
            )
            section_start = None
            section_lines = []

    lines = content.splitlines(keepends=True)
    for line_number, raw_line in enumerate(lines, 1):
        line = raw_line.rstrip("\r\n")
        if in_sprint and section is not None:
            if fence is None and HEADING.match(line):
                flush_section(line_number - 1)
            else:
                section_lines.append(raw_line)
        match = FENCE.match(line)
        if match:
            if fence is None and current is not None and not line.startswith(" "):
                flush()
            marker, rest = match.groups()
            if fence is None:
                fence = (marker[0], len(marker))
            elif marker[0] == fence[0] and len(marker) >= fence[1] and not rest.strip():
                fence = None
            if current is not None:
                current.append(line)
            continue
        if fence is not None:
            if current is not None:
                current.append(line)
            continue
        heading = HEADING.match(line)
        if heading and heading.group(1) == "##":
            flush()
            in_sprint = heading.group(2).startswith(target)
            section = None
            if in_sprint:
                found += 1
            continue
        if not in_sprint:
            continue
        if heading and heading.group(1) == "###":
            flush()
            title = heading.group(2)
            section = title if title in SECTIONS else None
            if section is not None:
                if section in seen_sections:
                    raise ValueError("duplicate sprint section: " + section)
                seen_sections.add(section)
                section_start = line_number + 1
            continue
        if section is not None and ITEM.match(line):
            flush()
            current = [line]
            current_line = line_number
        elif current is not None:
            if line and not line[0].isspace():
                flush()
            else:
                current.append(line)
    flush()
    flush_section(len(lines))
    if fence is not None:
        raise ValueError("unclosed fenced block")
    if found != 1:
        raise ValueError("sprint heading missing or ambiguous")
    missing = set(SECTIONS) - seen_sections
    if missing:
        raise ValueError("missing sprint sections: " + ", ".join(sorted(missing)))
    return {
        "format": "jitml-source-clause-inventory-v3",
        "source_sha256": hashlib.sha256(data).hexdigest(),
        "sprint": sprint,
        "historical": historical,
        "sections": section_spans,
        "clauses": clauses,
    }


def verify_review(observed, review, register):
    """Check a reviewed mapping covers this inventory and registered IDs exactly."""
    if not isinstance(review, dict) or set(review) != {"sprint", "historical", "source_sha256", "clauses"}:
        raise ValueError("invalid review fields")
    for field in ("sprint", "historical", "source_sha256"):
        if type(review[field]) is not type(observed[field]) or review[field] != observed[field]:
            raise ValueError("review identity mismatch: " + field)
    if not isinstance(review["clauses"], list) or not review["clauses"]:
        raise ValueError("empty or invalid review clauses")
    registered = []
    fence = None
    table_state = None
    for line in register.splitlines():
        match = FENCE.match(line)
        if match:
            if fence is None and table_state == "separator":
                raise ValueError("missing assignment table separator")
            table_state = None
            marker, rest = match.groups()
            if fence is None:
                fence = (marker[0], len(marker))
            elif marker[0] == fence[0] and len(marker) >= fence[1] and not rest.strip():
                fence = None
            continue
        if fence is not None:
            continue
        if line.startswith("| Assertion ID |"):
            columns = [part.strip() for part in line.strip("|").split("|")]
            if len(columns) != 4 or columns[2] != "Current sprint":
                raise ValueError("invalid assignment table header")
            table_state = "separator"
            continue
        if table_state == "separator":
            if not re.fullmatch(r"\|(?:\s*:?-+:?\s*\|){4}", line):
                raise ValueError("invalid assignment table separator")
            table_state = "rows"
            continue
        if table_state == "rows" and line.startswith("|"):
            columns = [part.strip() for part in line.strip("|").split("|")]
            if len(columns) != 4 or not columns[1] or not columns[3]:
                raise ValueError("invalid assignment table row")
            identity = re.fullmatch(r"`([^`]+)`", columns[0])
            if identity is None or not re.search(r"`[0-9]+\.[0-9]+`", columns[2]):
                raise ValueError("invalid assignment identity or owner")
            registered.append(identity.group(1))
        else:
            table_state = None
    if fence is not None:
        raise ValueError("unclosed register fence")
    if table_state == "separator":
        raise ValueError("missing assignment table separator")
    if len(registered) != len(set(registered)):
        raise ValueError("duplicate registered assignment ID")
    registered = set(registered)
    expected = {(c["section"], c["line"], c["text_sha256"]) for c in observed["clauses"]}
    actual = set()
    for clause in review["clauses"]:
        if not isinstance(clause, dict) or set(clause) != {"section", "line", "text_sha256", "assignments"}:
            raise ValueError("invalid reviewed clause fields")
        section, line, digest, assignments = (
            clause["section"], clause["line"], clause["text_sha256"], clause["assignments"]
        )
        if not isinstance(section, str) or type(line) is not int or not isinstance(digest, str):
            raise ValueError("invalid reviewed clause identity")
        key = (section, line, digest)
        if key in actual:
            raise ValueError("duplicate reviewed clause")
        actual.add(key)
        if not isinstance(assignments, list) or not assignments or not all(isinstance(x, str) for x in assignments):
            raise ValueError("invalid reviewed assignments")
        if len(assignments) != len(set(assignments)):
            raise ValueError("duplicate clause assignment")
        if any(not x.startswith(observed["sprint"] + ".") or x not in registered for x in assignments):
            raise ValueError("unknown or foreign assignment")
    if actual != expected:
        raise ValueError("review clause coverage mismatch")


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate JSON field: " + key)
        result[key] = value
    return result


def review_scope(observed, register):
    """Find the unique sprint/source review scope outside fenced examples."""
    visible = []
    fence = None
    for line in register.splitlines():
        match = FENCE.match(line)
        if match:
            marker, rest = match.groups()
            if fence is None:
                fence = (marker[0], len(marker))
            elif marker[0] == fence[0] and len(marker) >= fence[1] and not rest.strip():
                fence = None
            continue
        if fence is None:
            visible.append(line)
    if fence is not None:
        raise ValueError("unclosed register fence")
    mode = "historical" if observed["historical"] else "current"
    marker = f"<!-- source-clause-review:{observed['sprint']}:{mode} -->"
    positions = [i for i, line in enumerate(visible) if line == marker]
    if len(positions) != 1:
        raise ValueError("review marker missing or ambiguous")
    start_scope = positions[0] + 1
    end_scope = next(
        (
            i
            for i in range(start_scope, len(visible))
            if visible[i].startswith("#") or visible[i].startswith("<!-- source-clause-review:")
        ),
        len(visible),
    )
    scope = visible[start_scope:end_scope]
    positions = [i for i, line in enumerate(scope) if observed["source_sha256"] in line]
    if len(positions) != 1 or scope[positions[0]].count(observed["source_sha256"]) != 1:
        raise ValueError("review source hash missing or ambiguous")
    return scope, positions[0]


def review_from_register(observed, register):
    """Read the explicitly scoped sprint review table outside fenced examples."""
    scope, source_position = review_scope(observed, register)
    header = "| Section / line | Clause SHA-256 | Reviewed assignment IDs |"
    headers = [i for i, line in enumerate(scope) if line == header]
    if len(headers) != 1 or headers[0] <= source_position:
        raise ValueError("review table missing, ambiguous or before source hash")
    start = headers[0]
    if start + 1 >= len(scope) or not re.fullmatch(r"\|(?:\s*:?-+:?\s*\|){3}", scope[start + 1]):
        raise ValueError("invalid review table separator")
    rows = []
    for line in scope[start + 2 :]:
        if not line.startswith("|"):
            break
        match = re.fullmatch(
            r"\| (Deliverables|Validation|Remaining Work) / ([0-9]+) \| `([0-9a-f]{64})` \| (.+) \|",
            line,
        )
        if match is None:
            raise ValueError("invalid review table row")
        section, number, digest, references = match.groups()
        if not re.fullmatch(r"`[^`]+`(?:, `[^`]+`)*", references):
            raise ValueError("invalid review table assignments")
        rows.append(
            {
                "section": section,
                "line": int(number),
                "text_sha256": digest,
                "assignments": re.findall(r"`([^`]+)`", references),
            }
        )
    return {
        "sprint": observed["sprint"],
        "historical": observed["historical"],
        "source_sha256": observed["source_sha256"],
        "clauses": rows,
    }


def verify_section_review(observed, register):
    """Check exact section byte ranges and nonempty recorded dispositions."""
    scope, source_position = review_scope(observed, register)
    header = "| Section / lines | Section SHA-256 | Review disposition |"
    headers = [i for i, line in enumerate(scope) if line == header]
    if len(headers) != 1 or headers[0] <= source_position:
        raise ValueError("section review table missing, ambiguous or before source hash")
    start = headers[0]
    if start + 1 >= len(scope) or not re.fullmatch(r"\|(?:\s*:?-+:?\s*\|){3}", scope[start + 1]):
        raise ValueError("invalid section review table separator")
    actual = set()
    for line in scope[start + 2 :]:
        if not line.startswith("|"):
            break
        match = re.fullmatch(
            r"\| (Deliverables|Validation|Remaining Work) / ([0-9]+)–([0-9]+) \| `([0-9a-f]{64})` \| (.+) \|",
            line,
        )
        if match is None or not match.group(5).strip():
            raise ValueError("invalid section review row")
        section, first, last, digest, _ = match.groups()
        key = (section, int(first), int(last), digest)
        if key in actual:
            raise ValueError("duplicate section review")
        actual.add(key)
    expected = {(x["section"], x["first_line"], x["last_line"], x["sha256"]) for x in observed["sections"]}
    if actual != expected:
        raise ValueError("section review coverage mismatch")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("sprint")
    parser.add_argument("--historical", action="store_true")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--review", type=Path)
    group.add_argument("--review-from-register", action="store_true")
    parser.add_argument("--register", type=Path)
    parser.add_argument("--require-section-review", action="store_true")
    args = parser.parse_args()
    try:
        wants_review = args.review is not None or args.review_from_register
        if wants_review != (args.register is not None):
            raise ValueError("review and register must be supplied together")
        if args.require_section_review and not args.review_from_register:
            raise ValueError("section review requires review-from-register")
        result = inventory(args.source.read_bytes(), args.sprint, args.historical)
        if wants_review:
            register_bytes = args.register.read_bytes()
            register = register_bytes.decode("utf-8")
            if args.review_from_register:
                review = review_from_register(result, register)
                result["review_origin"] = "register"
            else:
                review_bytes = args.review.read_bytes()
                review = json.loads(review_bytes.decode("utf-8"), object_pairs_hook=unique_object)
                result["review_sha256"] = hashlib.sha256(review_bytes).hexdigest()
            verify_review(result, review, register)
            result["review_check"] = "structural-match"
            if args.require_section_review:
                verify_section_review(result, register)
                result["section_review_check"] = "structural-match"
            result["register_sha256"] = hashlib.sha256(register_bytes).hexdigest()
    except (OSError, UnicodeError, ValueError) as error:
        parser.exit(1, f"inventory refused: {error}\n")
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
