#!/usr/bin/env python3
"""Independent controls for retained-sprint clause extraction."""

import hashlib
import importlib.util
import json
import unittest
from copy import deepcopy
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "plan_clause_inventory", Path(__file__).with_name("plan-clause-inventory.py")
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

SOURCE = b"""# Plan
```md
## Sprint 4.2: fake
### Deliverables
- fake
```
## Sprint 4.2: Actual
### Deliverables
- First
  continued
- Second
### Validation
1. First validation
2. Second validation
```sh
- not a validation
```
### Remaining Work
- Unfinished
## Sprint 4.3: Later
### Deliverables
- other
"""


class ClauseInventoryTests(unittest.TestCase):
    def test_extracts_only_real_list_clauses(self):
        result = module.inventory(SOURCE, "4.2")
        self.assertEqual(
            [(x["section"], x["text"]) for x in result["clauses"]],
            [
                ("Deliverables", "- First\n  continued"),
                ("Deliverables", "- Second"),
                ("Validation", "1. First validation"),
                ("Validation", "2. Second validation"),
                ("Remaining Work", "- Unfinished"),
            ],
        )
        self.assertNotEqual(result["source_sha256"], module.inventory(SOURCE + b"\n", "4.2")["source_sha256"])
        self.assertEqual([x["line"] for x in result["clauses"]], [9, 11, 13, 14, 19])
        first = result["clauses"][0]
        self.assertEqual(first["text_sha256"], hashlib.sha256(b"- First\n  continued").hexdigest())
        changed = module.inventory(SOURCE.replace(b"- First\n", b"- Altered\n"), "4.2")
        self.assertNotEqual(first["text_sha256"], changed["clauses"][0]["text_sha256"])
        shifted = module.inventory(SOURCE.replace(b"# Plan\n", b"# Plan\n\n"), "4.2")
        self.assertEqual(first["text_sha256"], shifted["clauses"][0]["text_sha256"])
        self.assertEqual(first["line"] + 1, shifted["clauses"][0]["line"])
        self.assertEqual(
            [(x["section"], x["first_line"], x["last_line"]) for x in result["sections"]],
            [("Deliverables", 9, 11), ("Validation", 13, 17), ("Remaining Work", 19, 19)],
        )
        validation = result["sections"][1]
        self.assertEqual(
            validation["sha256"],
            hashlib.sha256(b"1. First validation\n2. Second validation\n```sh\n- not a validation\n```\n").hexdigest(),
        )
        changed_prose = module.inventory(SOURCE.replace(b"- not a validation", b"- altered example"), "4.2")
        self.assertEqual(result["clauses"], changed_prose["clauses"])
        self.assertNotEqual(validation["sha256"], changed_prose["sections"][1]["sha256"])
        crlf = module.inventory(SOURCE.replace(b"\n", b"\r\n"), "4.2")
        self.assertNotEqual(validation["sha256"], crlf["sections"][1]["sha256"])

    def test_rejects_ambiguous_missing_and_unclosed_inputs(self):
        for source, sprint in (
            (SOURCE, "4.9"),
            (SOURCE + b"\n## Sprint 4.2: duplicate\n", "4.2"),
            (SOURCE.replace(b"### Validation", b"### Other"), "4.2"),
            (SOURCE + b"\n```\n", "4.2"),
            (SOURCE, "4.2/../5"),
        ):
            with self.subTest(sprint=sprint, source=source[-30:]):
                with self.assertRaises(ValueError):
                    module.inventory(source, sprint)

    def test_historical_heading_is_explicit(self):
        source = SOURCE.replace(b"## Sprint 4.2: Actual", b"## Historical Sprint 4.2: Actual")
        self.assertEqual(len(module.inventory(source, "4.2", historical=True)["clauses"]), 5)
        with self.assertRaises(ValueError):
            module.inventory(source, "4.2")

    def test_review_requires_exact_source_clauses_and_registered_assignments(self):
        observed = module.inventory(SOURCE, "4.2")
        review = {
            key: observed[key] for key in ("sprint", "historical", "source_sha256")
        }
        review["clauses"] = [
            {key: item[key] for key in ("section", "line", "text_sha256")}
            | {"assignments": ["4.2.case"]}
            for item in observed["clauses"]
        ]
        header = "| Assertion ID | Retained obligation | Current sprint | Result class |\n|---|---|---|---|\n"
        row = "| `4.2.case` | owned | `290.1` | fixture |\n"
        register = header + row
        module.verify_review(observed, review, register)

        missing = deepcopy(review)
        missing["clauses"].pop()
        duplicate = deepcopy(review)
        duplicate["clauses"].append(deepcopy(duplicate["clauses"][0]))
        stale = deepcopy(review)
        stale["source_sha256"] = "0" * 64
        altered = deepcopy(review)
        altered["clauses"][0]["text_sha256"] = "0" * 64
        unknown = deepcopy(review)
        unknown["clauses"][0]["assignments"] = ["4.2.unknown"]
        foreign = deepcopy(review)
        foreign["clauses"][0]["assignments"] = ["4.3.case"]
        empty = deepcopy(review)
        empty["clauses"][0]["assignments"] = []
        repeated = deepcopy(review)
        repeated["clauses"][0]["assignments"] *= 2
        for bad in (missing, duplicate, stale, altered, unknown, foreign, empty, repeated):
            with self.subTest(bad=bad):
                with self.assertRaises(ValueError):
                    module.verify_review(observed, bad, register + "| `4.3.case` | owned | `290.1` | fixture |\n")
        with self.assertRaises(ValueError):
            module.verify_review(observed, review, register + register)
        with self.assertRaises(ValueError):
            module.verify_review(observed, review, "```md\n" + register + "```\n")
        with self.assertRaises(ValueError):
            module.verify_review(observed, review, register + "```md\n")
        with self.assertRaises(ValueError):
            module.verify_review(observed, review, row)
        with self.assertRaises(ValueError):
            module.verify_review(observed, review, header + "| `4.2.case` | owned | | fixture |\n")
        with self.assertRaises(ValueError):
            module.verify_review(observed, review, header.splitlines()[0] + "\n" + row)
        with self.assertRaises(ValueError):
            json.loads('{"sprint":"4.2","sprint":"4.2"}', object_pairs_hook=module.unique_object)

    def test_reads_review_from_register_without_accepting_fenced_or_ambiguous_tables(self):
        observed = module.inventory(SOURCE, "4.2")
        assignment = (
            "| Assertion ID | Retained obligation | Current sprint | Result class |\n"
            "|---|---|---|---|\n| `4.2.case` | owned | `290.1` | fixture |\n\n"
        )
        header = "| Section / line | Clause SHA-256 | Reviewed assignment IDs |\n|---|---|---|\n"
        rows = "".join(
            f"| {item['section']} / {item['line']} | `{item['text_sha256']}` | `4.2.case` |\n"
            for item in observed["clauses"]
        )
        marker = "<!-- source-clause-review:4.2:current -->\n"
        review_table = marker + observed["source_sha256"] + "\n\n" + header + rows
        register = assignment + review_table
        module.verify_review(observed, module.review_from_register(observed, register), register)
        sibling = "\n<!-- source-clause-review:4.3:current -->\n" + observed["source_sha256"] + "\n"
        module.verify_review(observed, module.review_from_register(observed, register + sibling), register)
        for bad in (
            assignment + "```md\n" + review_table + "```\n",
            register + observed["source_sha256"] + "\n",
            assignment + marker + observed["source_sha256"] + "\n## Another section\n" + header + rows,
            assignment + review_table.replace("`4.2.case` |\n", "`4.2.case`, text |\n", 1),
            register + marker,
            assignment + review_table.replace(":4.2:current", ":4.2:historical"),
        ):
            with self.subTest(bad=bad[-100:]):
                with self.assertRaises(ValueError):
                    module.review_from_register(observed, bad)

    def test_section_review_binds_all_section_bytes(self):
        observed = module.inventory(SOURCE, "4.2")
        header = "| Section / lines | Section SHA-256 | Review disposition |\n|---|---|---|\n"
        rows = [
            f"| {item['section']} / {item['first_line']}–{item['last_line']} | `{item['sha256']}` | reviewed |\n"
            for item in observed["sections"]
        ]
        prefix = "<!-- source-clause-review:4.2:current -->\n" + observed["source_sha256"] + "\n\n"
        register = prefix + header + "".join(rows)
        module.verify_section_review(observed, register)
        for bad in (
            prefix + header + "".join(rows[:-1]),
            register + rows[0],
            register.replace(observed["sections"][0]["sha256"], "0" * 64),
            register.replace("| reviewed |", "|  |", 1),
            prefix + "```md\n" + header + "".join(rows) + "```\n",
        ):
            with self.subTest(bad=bad[-100:]):
                with self.assertRaises(ValueError):
                    module.verify_section_review(observed, bad)


if __name__ == "__main__":
    unittest.main()
