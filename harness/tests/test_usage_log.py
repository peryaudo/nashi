#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the tokens per role that tools/usage-log records (PROMPT_AMENDMENTS item 29 (c)), run by
`make check` through test_merge_request.py.

Each test runs a copy of the tool in a throwaway tree, with HOME set to a directory of its own, so
the transcripts it reads are the ones the test wrote under ~/.claude/projects/<the tree's path>.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
USAGE_LOG = os.path.join(ROOT, "tools", "usage-log")
FABLE, OPUS = "claude-fable-5-2", "claude-opus-5-5"
START = 1700000000
KEYS = ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens", "output_tokens")
SESSION = "11111111-2222-3333-4444-555555555555"


def counts(i, cc, cr, o):
    return dict(zip(KEYS, (i, cc, cr, o)))


def stamp(offset):
    return time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime(START + offset)) + ".123Z"


def line(mid, usage, model=FABLE, at=10, **more):
    """One transcript line of an assistant message; `more` replaces or (with None) removes a key."""
    entry = {"type": "assistant", "uuid": "u-%s-%s" % (mid, at), "requestId": "req-%s" % mid, "timestamp": stamp(at),
             "message": {"id": mid, "model": model, "role": "assistant", "usage": usage}}
    for key, value in more.items():
        target = entry["message"] if key in ("id", "model", "usage") else entry
        if value is None:
            del target[key]
        else:
            target[key] = value
    return entry


class Tree(unittest.TestCase):
    cycle = 7

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = os.path.join(os.path.realpath(tmp.name), "repo.x")
        self.home = os.path.join(os.path.realpath(tmp.name), "home")
        for sub in ("tools", "harness/state"):
            os.makedirs(os.path.join(self.root, sub))
        os.makedirs(self.home)
        self.tool = shutil.copy(USAGE_LOG, os.path.join(self.root, "tools", "usage-log"))
        self.log = os.path.join(self.root, "harness", "usage.jsonl")
        self.projects = os.path.join(self.home, ".claude", "projects", self.root.replace("/", "-").replace(".", "-"))
        self.set_start(self.cycle, START)

    def set_start(self, cycle, value):
        with open(os.path.join(self.root, "harness", "state", "cycle-%d.start" % cycle), "w") as f:
            f.write("%s\n" % value)

    def run_tool(self, *args):
        proc = subprocess.run([sys.executable, "-B", self.tool, *args], text=True, capture_output=True, timeout=60,
                              env=dict(os.environ, HOME=self.home))
        return proc.returncode, proc.stdout, proc.stderr

    def write(self, relative, entries, text=None):
        """Writes a transcript below the project's transcript directory and returns its path."""
        path = os.path.join(self.projects, relative)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text if text is not None else "".join(json.dumps(e) + "\n" for e in entries))
        return path

    def supervisor(self, entries=None, name=SESSION, **kw):
        return self.write(name + ".jsonl", [line("sup-1", counts(1, 2, 3, 4))] if entries is None else entries, **kw)

    def agent(self, name, agent_type, entries, meta=True, session=SESSION, below="subagents"):
        path = self.write("%s/%s/agent-%s.jsonl" % (session, below, name), entries)
        if meta:
            with open(path[:-len(".jsonl")] + ".meta.json", "w") as f:
                json.dump({"agentType": agent_type, "description": "x"}, f)
        return path

    def log_bytes(self):
        with open(self.log, "rb") as f:
            return f.read()

    def records(self):
        return [json.loads(text) for text in self.log_bytes().decode().splitlines() if text.strip()]

    def record(self, *args, status=0):
        """Runs --cycle and returns the one record of the cycle; the run must end with `status`."""
        code, out, err = self.run_tool("--cycle", str(self.cycle), *args)
        self.assertEqual((code, out), (status, ""), err)
        found = [r for r in self.records() if r["cycle"] == self.cycle]
        self.assertEqual(len(found), 1)
        self.last_stderr = err
        return found[0]


class RoleTokensTest(Tree):
    def test_tokens_are_recorded_per_role_and_per_model_with_the_supervisor_as_a_role(self):
        self.supervisor([line("s1", counts(1, 20, 300, 4000)), line("s2", counts(5, 60, 700, 8000), at=20)])
        self.agent("a1", "nashi-implementer", [line("i1", counts(2, 3, 5, 7), model=OPUS)])
        self.agent("a2", "nashi-implementer", [line("i2", counts(10, 10, 10, 10), model=OPUS)], below="subagents/workflows/wf_1")
        self.agent("a3", "nashi-reviewer", [line("r1", counts(11, 13, 17, 19)), line("r2", counts(100, 200, 300, 400), model=OPUS)])
        record = self.record()
        # The table of §4.4.1 is still checked when the record is written: it warns, as before.
        self.assertEqual(self.last_stderr, "usage-log: cycle 7: role nashi-reviewer ran on %s; §4.4.1 fixes it to %s in that cycle\n" % (OPUS, FABLE))
        self.assertEqual(record["role_tokens"], {
            "supervisor": {FABLE: counts(6, 80, 1000, 12000)},
            "nashi-implementer": {OPUS: counts(12, 13, 15, 17)},
            "nashi-reviewer": {FABLE: counts(11, 13, 17, 19), OPUS: counts(100, 200, 300, 400)},
        })
        self.assertNotIn("role_tokens_missing", record)
        self.assertEqual(record["tokens"], {FABLE: counts(17, 93, 1017, 12019), OPUS: counts(112, 213, 315, 417)})
        self.assertEqual({role: sorted(models) for role, models in record["roles"].items()},
                         {"supervisor": [FABLE], "nashi-implementer": [OPUS], "nashi-reviewer": [FABLE, OPUS]})
        self.assertIs(record["complete"], True)

    def test_a_message_is_counted_once_however_many_lines_repeat_its_usage(self):
        usage = counts(3, 5, 7, 11)
        # One line per content block, and the same lines copied into the file of a resumed session.
        repeated = [line("m1", usage, at=10), line("m1", usage, at=11), line("m1", usage, at=12)]
        self.supervisor(repeated + [line("m2", usage, at=13)])
        self.supervisor(repeated, name="99999999-2222-3333-4444-555555555555")
        self.agent("a1", "nashi-fixer", [line("f1", usage, model=OPUS, at=10)] * 4)
        record = self.record()
        self.assertEqual(record["role_tokens"], {"supervisor": {FABLE: counts(6, 10, 14, 22)}, "nashi-fixer": {OPUS: usage}})
        self.assertEqual(record["tokens"], {FABLE: counts(6, 10, 14, 22), OPUS: usage})

    def test_lines_of_one_message_that_differ_count_the_largest_of_each(self):
        self.supervisor([line("m1", counts(9, 50, 70, 1), at=10), line("m1", counts(9, 50, 70, 800), at=11),
                         line("m1", counts(9, 50, 70, 30), at=12)])
        self.assertEqual(self.record()["role_tokens"], {"supervisor": {FABLE: counts(9, 50, 70, 800)}})

    def test_a_message_without_an_id_is_told_apart_by_its_request_and_then_by_its_line(self):
        one = counts(1, 1, 1, 1)
        self.supervisor([
            line("x", one, id=None, requestId="req-A", uuid="u1"), line("x", one, id=None, requestId="req-A", uuid="u2"),
            line("x", one, id=None, requestId="req-B", uuid="u3"),
            line("x", one, id=None, requestId=None, uuid="u4"), line("x", one, id=None, requestId=None, uuid="u5"),
            line("x", one, id=None, requestId=None, uuid="u5"),
        ])
        self.assertEqual(self.record()["role_tokens"], {"supervisor": {FABLE: counts(4, 4, 4, 4)}})

    def test_only_the_messages_of_the_cycle_are_counted(self):
        self.set_start(self.cycle + 1, START + 1000)
        one = counts(1, 1, 1, 1)
        self.supervisor([
            line("before", one, at=-1), line("first", one, at=0), line("last", one, at=999), line("after", one, at=1000),
            # A message begun before the cycle belongs to the record of the cycle before, whole.
            line("straddles-in", one, at=-1), line("straddles-in", one, at=1),
            # One begun in the cycle is counted here, whole, though its last line came after the end.
            line("straddles-out", counts(1, 1, 1, 1), at=999), line("straddles-out", counts(1, 1, 1, 50), at=1001),
        ])
        self.agent("a1", "nashi-helper", [line("h-before", one, model=OPUS, at=-5), line("h-after", one, model=OPUS, at=2000)])
        record = self.record()
        self.assertEqual(record["role_tokens"], {"supervisor": {FABLE: counts(3, 3, 3, 52)}})
        self.assertEqual(record["roles"], {"supervisor": [FABLE]})

    def test_without_an_end_everything_since_the_start_is_counted(self):
        self.supervisor([line("a", counts(1, 1, 1, 1), at=0), line("b", counts(1, 1, 1, 1), at=10 ** 6)])
        self.assertEqual(self.record()["role_tokens"], {"supervisor": {FABLE: counts(2, 2, 2, 2)}})

    def test_lines_that_are_no_assistant_usage_are_passed_over(self):
        self.supervisor([
            {"type": "user", "timestamp": stamp(1), "message": {"role": "user", "content": 'the word "usage" in a prompt'}},
            {"type": "attachment", "timestamp": stamp(1), "usage": {"input_tokens": 999}},
            line("syn", counts(0, 0, 0, 0), model="<synthetic>"),
            line("real", {"input_tokens": 4, "output_tokens": 6, "cache_read_input_tokens": None, "service_tier": "standard"}),
        ])
        self.assertEqual(self.record()["role_tokens"], {"supervisor": {FABLE: counts(4, 0, 0, 6)}})

    def test_a_transcript_without_a_meta_file_below_a_session_is_a_role_of_its_own(self):
        self.supervisor()
        self.agent("a1", None, [line("j1", counts(7, 7, 7, 7), model=OPUS)], meta=False)
        self.write(".hidden.jsonl", [line("h1", counts(1, 0, 0, 0))])
        self.assertEqual(self.record()["role_tokens"],
                         {"supervisor": {FABLE: counts(2, 2, 3, 4)}, "unknown-subagent": {OPUS: counts(7, 7, 7, 7)}})

    def test_the_snapshot_before_the_end_of_the_cycle_is_replaced_by_the_final_record(self):
        path = self.supervisor([line("s1", counts(1, 1, 1, 1))])
        first = self.record("--incomplete")
        self.assertEqual((first["complete"], first["role_tokens"]), (False, {"supervisor": {FABLE: counts(1, 1, 1, 1)}}))
        with open(path, "a") as f:
            f.write(json.dumps(line("s2", counts(1, 1, 1, 1), at=30)) + "\n")
        final = self.record("--limit-wait", "5")
        self.assertEqual((final["complete"], final["limit_wait_seconds"], final["role_tokens"]),
                         (True, 5, {"supervisor": {FABLE: counts(2, 2, 2, 2)}}))


class UnreadableTest(Tree):
    """A cycle whose transcripts cannot be read records the field as null, never as a table of zeros
    or of what happened to be readable."""

    def assert_missing(self, *reason):
        record = self.record(status=3)
        self.assertIn("role_tokens", record)
        self.assertIsNone(record["role_tokens"])
        missing = record["role_tokens_missing"]
        self.assertTrue(missing and all(isinstance(m, str) for m in missing), missing)
        for part in reason:
            self.assertTrue(any(part in m for m in missing), (part, missing))
            self.assertIn(part, self.last_stderr)
        self.assertIn("usage-log: cycle %d is recorded with the tokens per role missing (null)\n" % self.cycle, self.last_stderr)
        code, out, err = self.run_tool("--roles", str(self.cycle))
        self.assertEqual((code, err), (0, ""))
        self.assertTrue(out.startswith("Tokens per role, cycle %d: missing, the transcripts could not be read (" % self.cycle), out)
        self.assertEqual(out.count("\n"), 1)
        return record

    def assert_read(self):
        record = self.record()
        self.assertIsInstance(record["role_tokens"], dict)
        self.assertNotIn("role_tokens_missing", record)
        return record

    def test_no_transcript_directory(self):
        record = self.assert_missing("the transcript directory ~/.claude/projects/", "is not a directory")
        self.assertEqual((record["tokens"], record["roles"]), ({}, {}))
        os.makedirs(os.path.dirname(self.projects))
        with open(self.projects, "w") as f:
            f.write("a file\n")
        self.assert_missing("is not a directory")

    def test_a_directory_without_a_session_of_the_cycle(self):
        os.makedirs(self.projects)
        self.assert_missing("no message of a supervisor session of the cycle was found")
        # Subagents alone do not make a cycle: the session that launched them is missing.
        self.agent("a1", "nashi-helper", [line("h1", counts(1, 1, 1, 1), model=OPUS)])
        record = self.assert_missing("no message of a supervisor session of the cycle was found")
        self.assertEqual(record["tokens"], {OPUS: counts(1, 1, 1, 1)})
        # Nor does a session whose messages all lie in another cycle.
        self.supervisor([line("old", counts(1, 1, 1, 1), at=-50)])
        self.assert_missing("no message of a supervisor session of the cycle was found")
        self.supervisor([line("now", counts(1, 1, 1, 1), at=50)])
        self.assert_read()

    def test_a_line_that_cannot_be_read(self):
        good = json.dumps(line("ok", counts(1, 2, 3, 4))) + "\n"
        whole = json.dumps(line("cut", counts(5, 5, 5, 5)))
        cases = {
            "cut off": whole[:-25],
            "not JSON": '{"usage": nope}\n',
            "not an object": '["usage", 1]\n',
            "bad bytes": None,
        }
        for name, bad in cases.items():
            with self.subTest(name):
                path = self.supervisor(text=good + (bad or ""))
                if bad is None:
                    with open(path, "ab") as f:
                        f.write(b'{"type": "assistant", "x": "\xff\xfe", "message": {"usage": {}}}\n')
                record = self.assert_missing("%s.jsonl line 2: " % SESSION)
                self.assertEqual(record["tokens"], {FABLE: counts(1, 2, 3, 4)})
                self.assertEqual(record["roles"], {"supervisor": [FABLE]})
        self.supervisor(text=good + whole + "\n")
        self.assertEqual(self.assert_read()["role_tokens"], {"supervisor": {FABLE: counts(6, 7, 8, 9)}})

    def test_a_count_that_is_not_a_whole_number_of_zero_or_more(self):
        values = {"NaN": "NaN", "Infinity": "Infinity", "1e999": "1e999", "-1": "-1", "1.5": "1.5", "2.0": "2.0",
                  '"7"': '"7"', "true": "true", "[1]": "[1]", "{}": "{}"}
        for key in KEYS:
            for name, value in values.items():
                with self.subTest(key=key, value=name):
                    text = json.dumps(line("bad", counts(1, 1, 1, 1))).replace('"%s": 1' % key, '"%s": %s' % (key, value))
                    self.assertIn('"%s": %s' % (key, value), text)
                    self.supervisor(text=json.dumps(line("ok", counts(1, 2, 3, 4))) + "\n" + text + "\n")
                    record = self.assert_missing("line 2: %s is " % key, "not a whole number of zero or more")
                    # The message is not counted in part either.
                    self.assertEqual(record["tokens"], {FABLE: counts(1, 2, 3, 4)})
        self.supervisor([line("big", counts(10 ** 15, 0, 0, 0))])
        self.assertEqual(self.assert_read()["role_tokens"], {"supervisor": {FABLE: counts(10 ** 15, 0, 0, 0)}})

    def test_an_assistant_usage_that_cannot_be_placed(self):
        usage = counts(1, 1, 1, 1)
        cases = {
            "an assistant message without a usable timestamp": [
                line("m", usage, timestamp=None), line("m", usage, timestamp="yesterday"), line("m", usage, timestamp=17),
                line("m", usage, timestamp="")],
            "an assistant message without a model": [line("m", usage, model=None), line("m", usage, model=""), line("m", usage, model=3)],
            "an assistant message without an id": [line("m", usage, id=None, requestId=None, uuid=None),
                                                   line("m", usage, id="", requestId=7, uuid=[])],
            "a usage that is not an object": [line("m", [1, 2]), line("m", "many")],
        }
        for reason, entries in cases.items():
            for number, entry in enumerate(entries):
                with self.subTest(reason=reason, entry=number):
                    self.supervisor([line("ok", usage), entry])
                    record = self.assert_missing("line 2: " + reason)
                    self.assertEqual(record["tokens"], {FABLE: usage})

    def test_a_bad_line_of_another_cycle_does_not_take_this_cycle_with_it(self):
        self.set_start(self.cycle + 1, START + 1000)
        bad = json.dumps(line("bad", counts(1, 1, 1, 1), at=-10)).replace('"input_tokens": 1', '"input_tokens": -4')
        late = json.dumps(line("late", counts(1, 1, 1, 1), at=1000)).replace('"model": "%s"' % FABLE, '"model": 5')
        self.assertIn("-4", bad)
        self.assertIn('"model": 5', late)
        good = json.dumps(line("ok", counts(1, 2, 3, 4), at=5))
        self.supervisor(text="\n".join([bad, good, late]) + "\n")
        self.assertEqual(self.assert_read()["role_tokens"], {"supervisor": {FABLE: counts(1, 2, 3, 4)}})
        self.supervisor(text="\n".join([bad.replace(stamp(-10), stamp(0)), good]) + "\n")
        self.assert_missing("line 1: input_tokens is -4")
        self.supervisor(text="\n".join([good, late.replace(stamp(1000), stamp(999))]) + "\n")
        self.assert_missing("line 2: an assistant message without a model")

    def test_a_meta_file_that_does_not_name_the_agent_type(self):
        self.supervisor()
        path = self.agent("a1", "nashi-fixer", [line("f1", counts(9, 9, 9, 9), model=OPUS)])
        meta = path[:-len(".jsonl")] + ".meta.json"
        self.assertEqual(self.assert_read()["role_tokens"]["nashi-fixer"], {OPUS: counts(9, 9, 9, 9)})
        for name, text in {"cut off": '{"agentType": "nashi-fi', "empty": "", "a list": '["nashi-fixer"]', "no type": '{"description": "x"}',
                           "empty type": '{"agentType": ""}', "a number": '{"agentType": 4}', "null": '{"agentType": null}'}.items():
            with self.subTest(name):
                with open(meta, "w") as f:
                    f.write(text)
                record = self.assert_missing("agent-a1.meta.json: ")
                self.assertEqual(record["tokens"], {FABLE: counts(1, 2, 3, 4), OPUS: counts(9, 9, 9, 9)})
        os.remove(meta)
        os.mkdir(meta)
        self.assert_missing("agent-a1.meta.json: not a regular file")
        os.rmdir(meta)
        os.symlink(os.path.join(self.home, "nowhere"), meta)
        self.assert_missing("agent-a1.meta.json: ")

    def test_an_entry_that_is_no_regular_transcript_file(self):
        self.supervisor()
        target = os.path.join(self.home, "elsewhere.jsonl")
        with open(target, "w") as f:
            f.write(json.dumps(line("linked", counts(50, 50, 50, 50))) + "\n")
        other = os.path.join(self.home, "elsewhere")
        os.makedirs(os.path.join(other, "deep"))
        shutil.copy(target, os.path.join(other, "deep", "agent-z.jsonl"))
        os.makedirs(os.path.join(self.projects, SESSION, "subagents"))

        def link(path):
            os.symlink(target, path)

        def dangling(path):
            os.symlink(os.path.join(self.home, "nowhere"), path)

        def directory(path):
            os.makedirs(os.path.join(path, "inner"))
            with open(os.path.join(path, "inner", "agent-q.jsonl"), "w") as f:
                f.write(json.dumps(line("inner", counts(50, 50, 50, 50))) + "\n")

        def upper(path):
            shutil.copy(target, path)

        cases = [
            ("a symbolic link", "linked.jsonl", link, "linked.jsonl: not a regular file"),
            ("a dangling link", "dangling.jsonl", dangling, "dangling.jsonl: not a regular file"),
            ("a FIFO", SESSION + "/subagents/agent-fifo.jsonl", os.mkfifo, "agent-fifo.jsonl: not a regular file"),
            ("a directory with the suffix", "dir.jsonl", directory, "dir.jsonl: not a regular file"),
            ("a suffix in another case", "SHOUT.JSONL", upper, "SHOUT.JSONL: the suffix differs from .jsonl in case"),
            ("a suffix in mixed case", SESSION + "/subagents/agent-m.JsonL", upper, "agent-m.JsonL: the suffix differs"),
            ("a link to a directory", SESSION + "/linked-dir", lambda path: os.symlink(other, path),
             "linked-dir: a symbolic link to a directory, not followed"),
        ]
        for name, relative, make, reason in cases:
            with self.subTest(name):
                path = os.path.join(self.projects, relative)
                make(path)
                try:
                    record = self.assert_missing(reason)
                    # Nothing behind the entry was counted.
                    self.assertEqual(record["tokens"], {FABLE: counts(1, 2, 3, 4)})
                    os.utime(path, (START - 100, START - 100), follow_symlinks=False)
                    if name in ("a link to a directory", "a directory with the suffix", "a symbolic link"):
                        # The entry's own time says nothing of what was written behind it in the
                        # cycle: it is still reported (R44, R49), and nothing behind it is counted.
                        record = self.assert_missing(reason)
                        self.assertEqual(record["tokens"], {FABLE: counts(1, 2, 3, 4)})
                    else:
                        # An entry no one touched since before the cycle is none of the cycle's.
                        self.assert_read()
                    if name == "a symbolic link":
                        # A link whose target was not written in the cycle either is none of it.
                        os.utime(target, (START - 100, START - 100))
                        try:
                            self.assert_read()
                            os.utime(path, (START, START), follow_symlinks=False)
                            self.assert_missing(reason)
                        finally:
                            os.utime(target)
                finally:
                    if os.path.isdir(path) and not os.path.islink(path):
                        shutil.rmtree(path)
                    else:
                        os.remove(path)
                self.assertEqual(self.assert_read()["role_tokens"], {"supervisor": {FABLE: counts(1, 2, 3, 4)}})

    def test_a_file_or_directory_that_cannot_be_opened(self):
        if os.geteuid() == 0:
            self.skipTest("the superuser opens every file")
        self.supervisor()
        path = self.agent("a1", "nashi-fixer", [line("f1", counts(9, 9, 9, 9), model=OPUS)])
        os.chmod(path, 0)
        self.addCleanup(os.chmod, path, 0o644)
        record = self.assert_missing("agent-a1.jsonl: Permission denied")
        self.assertEqual(record["tokens"], {FABLE: counts(1, 2, 3, 4)})
        os.chmod(path, 0o644)
        self.assert_read()
        closed = os.path.dirname(path)
        os.chmod(closed, 0)
        self.addCleanup(os.chmod, closed, 0o755)
        self.assert_missing("subagents: Permission denied")

    def test_a_file_not_modified_since_the_cycle_began_is_not_read(self):
        self.supervisor()
        path = self.supervisor(name="00000000-2222-3333-4444-555555555555", text="{\"usage\": cut\n")
        self.assert_missing("line 1: ")
        os.utime(path, (START - 1, START - 1))
        self.assert_read()
        os.utime(path, (START, START))
        self.assert_missing("line 1: ")

    def test_many_reasons_are_recorded_in_short(self):
        self.supervisor(text="".join('{"usage": cut %d\n' % i for i in range(40)))
        record = self.assert_missing("line 1: ")
        self.assertEqual(len(record["role_tokens_missing"]), 6)
        self.assertEqual(record["role_tokens_missing"][-1], "and 35 more")
        self.assertLess(len(json.dumps(record)), 2000)


OLD_LINES = (
    '{"cycle": 1, "complete": true,   "tokens": {"claude-fable-5-2": {"output_tokens": 5, "input_tokens": 1}}, "roles": {"supervisor": ["claude-fable-5-2"]}}\n'
    '\n'
    '{"roles":{"supervisor":["claude-fable-5-2"]},"note":"caf\u00e9 \\u00e9","cycle":2,"complete":true,"limit_wait_seconds":4,"tokens":{}}\n'
    '{"cycle": 3, "complete": false, "tokens": {}, "roles": {}}\n'
)


class LogLinesTest(Tree):
    """Lines already in harness/usage.jsonl are not rewritten."""

    def setUp(self):
        super().setUp()
        self.supervisor()
        with open(self.log, "w", encoding="utf-8") as f:
            f.write(OLD_LINES)
        self.old = OLD_LINES.encode("utf-8")

    def test_a_new_cycle_is_appended_and_every_other_line_stays_byte_for_byte(self):
        record = self.record()
        now = self.log_bytes()
        self.assertEqual(now[:len(self.old)], self.old)
        added = now[len(self.old):]
        self.assertEqual(added, (json.dumps(record, sort_keys=True) + "\n").encode())
        self.assertEqual(record["role_tokens"], {"supervisor": {FABLE: counts(1, 2, 3, 4)}})
        # Running again writes the cycle's own line in its place and nothing else.
        self.supervisor([line("sup-1", counts(1, 2, 3, 4)), line("sup-2", counts(1, 0, 0, 0), at=20)])
        again = self.record()
        self.assertEqual(again["role_tokens"], {"supervisor": {FABLE: counts(2, 2, 3, 4)}})
        self.assertEqual(self.log_bytes(), self.old + (json.dumps(again, sort_keys=True) + "\n").encode())

    def test_the_line_of_a_cycle_is_replaced_where_it_stands(self):
        self.cycle = 3
        self.set_start(3, START)
        self.set_start(4, START + 500)
        with open(self.log, "a") as f:
            f.write('{"cycle": 4,  "complete": true, "tokens": {}, "roles": {}}\n')
        record = self.record()
        lines = self.log_bytes().split(b"\n")
        before = (OLD_LINES + '{"cycle": 4,  "complete": true, "tokens": {}, "roles": {}}\n').encode().split(b"\n")
        self.assertEqual(lines[:3] + lines[4:], before[:3] + before[4:])
        self.assertEqual(json.loads(lines[3]), record)
        self.assertEqual(record["role_tokens"], {"supervisor": {FABLE: counts(1, 2, 3, 4)}})

    def test_a_complete_line_written_before_the_field_is_refused(self):
        for cycle in (1, 2):
            with self.subTest(cycle=cycle):
                self.set_start(cycle, START)
                for extra in ([], ["--incomplete"], ["--limit-wait", "9"]):
                    code, out, err = self.run_tool("--cycle", str(cycle), *extra)
                    self.assertEqual((code, out), (2, ""))
                    self.assertEqual(err, "usage-log: the line of cycle %d was written before the tokens per role were recorded "
                                          "and is not rewritten (PROMPT_AMENDMENTS item 29 (c))\n" % cycle)
                    self.assertEqual(self.log_bytes(), self.old)

    def test_the_wait_and_the_discard_of_an_old_line_change_that_line_only_and_add_no_field(self):
        self.set_start(2, START)
        self.assertEqual(self.run_tool("--cycle", "2", "--add-wait", "6"), (0, "", ""))
        self.assertEqual(self.run_tool("--cycle", "2", "--discarded", "ADR-0099"), (0, "", ""))
        lines, before = self.log_bytes().split(b"\n"), self.old.split(b"\n")
        self.assertEqual(lines[:2] + lines[3:], before[:2] + before[3:])
        self.assertEqual(json.loads(lines[2]), dict(json.loads(before[2]), limit_wait_seconds=10, output_discarded="ADR-0099"))
        self.assertNotIn(b"role_tokens", self.log_bytes())

    def test_a_log_without_a_final_newline_keeps_its_last_line(self):
        with open(self.log, "wb") as f:
            f.write(self.old[:-1])
        record = self.record()
        self.assertEqual(self.log_bytes(), self.old + (json.dumps(record, sort_keys=True) + "\n").encode())

    def test_the_log_of_the_repository_is_kept_as_it_is(self):
        with open(os.path.join(ROOT, "harness", "usage.jsonl"), "rb") as f:
            real = f.read()
        self.assertTrue(real.strip())
        with open(self.log, "wb") as f:
            f.write(real)
        self.cycle = 1 + max(json.loads(text)["cycle"] for text in real.decode().splitlines() if text.strip())
        self.set_start(self.cycle, START)
        record = self.record()
        self.assertEqual(self.log_bytes(), real + (json.dumps(record, sort_keys=True) + "\n").encode())

    def test_a_log_that_cannot_be_used_is_reported_and_left_alone(self):
        cases = {
            "harness/usage.jsonl line 2 is not a JSON object": '{"cycle": 1, "complete": true}\n{"cycle": 2,\n',
            "harness/usage.jsonl line 1 is not a JSON object": '[1, 2]\n',
            "harness/usage.jsonl line 3 is not a JSON object": '{"cycle": 1}\n\n7\n',
        }
        for message, text in cases.items():
            for args in (["--cycle", str(self.cycle)], ["--roles", "1"], ["--verify"], ["--summary"]):
                with self.subTest(message=message, args=args):
                    with open(self.log, "w") as f:
                        f.write(text)
                    self.assertEqual(self.run_tool(*args), (2, "", "usage-log: %s\n" % message))
                    self.assertEqual(self.log_bytes(), text.encode())
        with open(self.log, "wb") as f:
            f.write(b'{"cycle": 1, "note": "\xff"}\n')
        code, out, err = self.run_tool("--cycle", str(self.cycle))
        self.assertEqual((code, out), (2, ""))
        self.assertTrue(err.startswith("usage-log: harness/usage.jsonl cannot be read: "), err)

    def test_a_log_that_cannot_be_written_is_reported(self):
        if os.geteuid() == 0:
            self.skipTest("the superuser writes everywhere")
        harness = os.path.dirname(self.log)
        os.chmod(harness, 0o555)
        self.addCleanup(os.chmod, harness, 0o755)
        code, out, err = self.run_tool("--cycle", str(self.cycle))
        self.assertEqual((code, out), (2, ""))
        self.assertTrue(err.startswith("usage-log: harness/usage.jsonl cannot be written: "), err)
        self.assertEqual(err.count("\n"), 1)
        self.assertEqual(self.log_bytes(), self.old)

    def test_two_lines_of_the_cycle_are_reported_and_left_alone(self):
        text = '{"cycle": 7, "complete": false, "role_tokens": null}\n' * 2
        with open(self.log, "w") as f:
            f.write(text)
        self.assertEqual(self.run_tool("--cycle", "7"), (2, "", "usage-log: harness/usage.jsonl holds 2 lines of cycle 7\n"))
        self.assertEqual(self.log_bytes(), text.encode())

    def test_a_start_that_is_missing_or_no_time_is_reported_and_nothing_is_written(self):
        state = os.path.join(self.root, "harness", "state")
        for name, text in {"missing": None, "empty": "", "a word": "soon\n", "NaN": "nan\n", "infinite": "inf\n", "negative": "-5\n"}.items():
            for which in (self.cycle, self.cycle + 1):
                if text is None and which != self.cycle:
                    continue
                with self.subTest(name, cycle=which):
                    self.set_start(self.cycle, START)
                    path = os.path.join(state, "cycle-%d.start" % which)
                    if text is None:
                        os.remove(path)
                    else:
                        with open(path, "w") as f:
                            f.write(text)
                    code, out, err = self.run_tool("--cycle", str(self.cycle))
                    self.assertEqual((code, out), (2, ""))
                    self.assertTrue(err.startswith("usage-log: %s " % path) and err.endswith("cannot tell when cycle %d began\n" % which), err)
                    self.assertEqual(self.log_bytes(), self.old)
                    if which != self.cycle:
                        os.remove(path)


class RolesSummaryTest(Tree):
    def put(self, *records, text=None):
        with open(self.log, "w") as f:
            f.write(text if text is not None else "".join(json.dumps(r) + "\n" for r in records))

    def roles(self, cycle=7):
        before = self.log_bytes() if os.path.exists(self.log) else None
        result = self.run_tool("--roles", str(cycle))
        self.assertEqual(self.log_bytes() if os.path.exists(self.log) else None, before, "--roles wrote the log")
        return result

    def test_the_summary_of_one_cycle(self):
        table = {
            "nashi-reviewer": {OPUS: counts(0, 999, 1000, 999949), FABLE: counts(48, 190616, 938252, 22744)},
            "supervisor": {FABLE: counts(134, 689999, 6920941, 25939)},
            "nashi-helper-critical": {OPUS: counts(999950, 1234567, 53030572, 12)},
        }
        self.put({"cycle": 6, "complete": True, "role_tokens": {"supervisor": {FABLE: counts(1, 1, 1, 1)}}},
                 {"cycle": 7, "complete": True, "role_tokens": table})
        self.assertEqual(self.roles(), (0, "\n".join([
            "Tokens per role, cycle 7 (input / cache creation / cache read / output):",
            "- supervisor, claude-fable-5-2: 134 / 690.0k / 6.92M / 25.9k",
            "- nashi-helper-critical, claude-opus-5-5: 1.00M / 1.23M / 53.03M / 12",
            "- nashi-reviewer, claude-fable-5-2: 48 / 190.6k / 938.3k / 22.7k",
            "- nashi-reviewer, claude-opus-5-5: 0 / 999 / 1.0k / 999.9k",
        ]) + "\n", ""))
        self.assertEqual(self.roles(6), (0, "Tokens per role, cycle 6 (input / cache creation / cache read / output):\n"
                                            "- supervisor, claude-fable-5-2: 1 / 1 / 1 / 1\n", ""))

    def test_the_summary_is_that_of_what_the_cycle_recorded(self):
        # The transcripts are not there any more when the summary is asked for: it reads the log only.
        self.supervisor([line("s1", counts(1200, 0, 3400000, 56))])
        self.agent("a1", "nashi-probe-author", [line("p1", counts(7, 8, 9, 10), model=OPUS)])
        self.record("--incomplete")
        shutil.rmtree(os.path.join(self.home, ".claude"))
        self.assertEqual(self.roles(), (0, "Tokens per role, cycle 7, record not final (input / cache creation / cache read / output):\n"
                                           "- supervisor, claude-fable-5-2: 1.2k / 0 / 3.40M / 56\n"
                                           "- nashi-probe-author, claude-opus-5-5: 7 / 8 / 9 / 10\n", ""))

    def test_a_cycle_without_the_field_is_said_to_have_none(self):
        self.put(text=OLD_LINES)
        self.assertEqual(self.roles(1), (0, "Tokens per role, cycle 1: not recorded (the line was written before the field existed)\n", ""))
        self.assertEqual(self.roles(3), (0, "Tokens per role, cycle 3, record not final: not recorded "
                                            "(the line was written before the field existed)\n", ""))

    def test_a_cycle_whose_field_is_missing_is_said_to_miss_it(self):
        self.put({"cycle": 7, "complete": True, "role_tokens": None, "role_tokens_missing": ["a.jsonl line 2: cut", "and 3 more"]})
        self.assertEqual(self.roles(), (0, "Tokens per role, cycle 7: missing, the transcripts could not be read "
                                           "(a.jsonl line 2: cut; and 3 more)\n", ""))
        for why in (None, [], "text", [1]):
            with self.subTest(why=why):
                self.put({"cycle": 7, "complete": True, "role_tokens": None, "role_tokens_missing": why})
                self.assertEqual(self.roles(), (0, "Tokens per role, cycle 7: missing, the transcripts could not be read "
                                                   "(the record gives no reason)\n", ""))

    def test_a_cycle_the_log_does_not_hold_once_fails(self):
        self.assertEqual(self.roles(), (2, "", "usage-log: harness/usage.jsonl holds no line of cycle 7\n"))
        self.put({"cycle": 6, "role_tokens": {}}, {"cycle": "7", "role_tokens": {}}, {"cycle": 7.5}, {"role_tokens": {}})
        self.assertEqual(self.roles(), (2, "", "usage-log: harness/usage.jsonl holds no line of cycle 7\n"))
        one = {"cycle": 7, "complete": True, "role_tokens": {"supervisor": {FABLE: counts(1, 1, 1, 1)}}}
        self.put(one, {"cycle": 8}, one)
        self.assertEqual(self.roles(), (2, "", "usage-log: harness/usage.jsonl holds 2 lines of cycle 7\n"))

    def test_a_table_that_is_no_table_of_counts_fails(self):
        good = counts(1, 1, 1, 1)
        tables = {
            "is not a table of roles": [{}, [], 0, "x", False],
            "holds no models for role supervisor": [{"supervisor": {}}, {"supervisor": None}, {"supervisor": [FABLE]}],
            "holds no whole counts for role supervisor on " + FABLE: [
                {"supervisor": {FABLE: None}}, {"supervisor": {FABLE: {}}}, {"supervisor": {FABLE: dict(good, output_tokens=None)}},
                {"supervisor": {FABLE: dict(good, input_tokens=-1)}}, {"supervisor": {FABLE: dict(good, input_tokens=1.5)}},
                {"supervisor": {FABLE: dict(good, cache_read_input_tokens=True)}},
                {"supervisor": {FABLE: dict(good, cache_creation_input_tokens="3")}},
                {"supervisor": {FABLE: {k: v for k, v in good.items() if k != "cache_creation_input_tokens"}}}],
        }
        for message, values in tables.items():
            for value in values:
                with self.subTest(value=value):
                    self.put({"cycle": 7, "complete": True, "role_tokens": value})
                    self.assertEqual(self.roles(), (2, "", "usage-log: the role_tokens of cycle 7 %s\n" % message))
        self.put(text='{"cycle": 7, "role_tokens": {"supervisor": {"%s": {"input_tokens": NaN, "output_tokens": 1, '
                      '"cache_read_input_tokens": 1, "cache_creation_input_tokens": 1}}}}\n' % FABLE)
        self.assertEqual(self.roles()[0], 2)


class DocumentsTest(unittest.TestCase):
    def test_the_tool_says_which_files_it_reads(self):
        proc = subprocess.run([sys.executable, "-B", "-c", "import ast, sys; print(ast.get_docstring(ast.parse(open(sys.argv[1]).read())))",
                               USAGE_LOG], text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        for part in ("The files --cycle N reads:", "harness/state/cycle-N.start", "harness/state/cycle-<N+1>.start",
                     "~/.claude/projects/<the repository's absolute path", "<session>.jsonl",
                     "<session>/subagents/**/agent-<id>.jsonl", "agent-<id>.meta.json", "tools/usage-log --roles N"):
            self.assertIn(part, proc.stdout)

    def test_the_cycle_procedure_puts_the_summary_into_the_record_of_the_cycle(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            steps = f.read().split("\n10. ")
        self.assertEqual(len(steps), 2)
        step = " ".join(steps[1].split("\n11. ")[0].split())
        for part in ("`tools/usage-log --cycle <n> --incomplete`", "`tools/usage-log --roles <n>`", "`## Tokens per role` of `PROGRESS.md`",
                     "exactly as printed", "never a number of your own"):
            self.assertIn(part, step)


if __name__ == "__main__":
    unittest.main()
