# SPDX-License-Identifier: Apache-2.0
"""Read forms shared by the task text and hook diagnostics (ADR-0337)."""
import os
import shlex


GOLDEN = "conformance/goldens/Foundation/AttributedString/u1_string_description_empty.json"
ORACLE = "oracle/results/request-id.json"
RECORDING = "Tests/BlurApp/recorded-trees.json"
JSON_READER = "python3 -c 'import json, sys; print(json.load(sys.stdin))'"
LITERAL_PROGRAM = "python3 -c 'for word in (1, 2): print(word)'"
REPLAY_OUTPUT = ("For output from your own command, rerun that read-only command with a narrower "
                 "file, filter, or line range. For a reproducible read, pipe its output through "
                 "`sed -n '1,80p'`, then request the next range.")


def json_read(path):
    return f"cat {shlex.quote(str(path))} | {JSON_READER}"


def scoped_reads(path, scope, *, revision="main", comparison="main HEAD"):
    return {
        "diff": f"git diff {comparison} -- {path}",
        "show": f"git show {revision}:{path} -- {path}",
        "log": f"git log -p {revision} -- {path}",
        "grep": f"git grep -n SPDX {revision} -- {scope}",
        "search": f"rg -n SPDX {scope}",
        "commit": f"git commit --dry-run -- {path}",
    }


def role_paths(role, directory):
    if role == "implementer":
        if os.path.basename(directory).startswith("harness_"):
            return "harness/flow_common.py", "harness/"
        return "Sources/Foundation/AttributedString/AttributeRuns.swift", "Sources/Foundation/"
    if role == "probe-author":
        return "conformance/probes/Foundation/AttributedString/u1_string_description_empty.swift", "conformance/probes/Foundation/"
    if role == "spec-author":
        return "docs/spec/Foundation/AttributedString.md", "docs/spec/Foundation/"
    return "DECISIONS.md", "DECISIONS.md"


def read_examples(role, directory, root):
    path, scope = role_paths(role, directory)
    records = (json_read(GOLDEN), json_read(os.path.join(root, ORACLE)), json_read(RECORDING))
    if role == "reviewer":
        branch = "item/example"
        return (*records, f"git diff main...{branch} -- . ':!conformance/goldens'",
                f"git show {branch} -- {path}", "rg -n 'Not probed' docs/spec/Foundation/AttributedString.md",
                LITERAL_PROGRAM)
    reads = scoped_reads(path, scope)
    examples = (*records, reads["diff"], reads["show"], reads["search"], LITERAL_PROGRAM)
    if role in {"console", "planner"}:
        return (*examples, f"git diff HEAD -- {path}")
    return (*examples, reads["commit"])


def read_task(role, directory, root, task):
    examples = "\n".join(f"- `{command}`" for command in read_examples(role, directory, root))
    return ("Read forms (replace sample paths and revisions with those for your task and use only files within your role's access):\n"
            f"{examples}\n{REPLAY_OUTPUT}\n\n{task}")
