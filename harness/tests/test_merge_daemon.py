#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/merge-daemon and of `harness/step queue-merge` (PROMPT_AMENDMENTS item 37 (a)),
run by `make check` through test_merge_request.py.

A root worktree holds the daemon and a shard worktree beside it, as in .worktrees/. In the shard,
harness/merge-request is a stand-in that prints what the test gives, built by the real script's own
lost() and sendback() so that a renamed field or a reworded prefix there fails these tests, appends
the line the real one appends to harness/state/merge-log.jsonl, and exits with the status its
docstring gives (0 merged, 1 not merged). harness/item is a stand-in that records the reverts asked
of it. Each test reads the result file the daemon wrote, which harness/CYCLE.md step 7 records: the
reading of merge-request's output that the workflows did until this daemon took it over (merged and
sendback only with their exit status, refused for a refusal before judging, lost for the rest), and
the revert of a unit that was sent back.
"""
import importlib.machinery
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GIT_ENV = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
GIT_ENV.update(GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")


def load(path, name):
    loader = importlib.machinery.SourceFileLoader(name, path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    before = sys.dont_write_bytecode
    sys.dont_write_bytecode = True
    try:
        loader.exec_module(module)
    finally:
        sys.dont_write_bytecode = before
    return module


MERGE_REQUEST = load(os.path.join(ROOT, "harness", "merge-request"), "nashi_merge_request_for_daemon")
MERGED = {"merged": True, "status": "merged", "judged": True, "reason": "merged"}
SENDBACK = MERGE_REQUEST.sendback("make check failed on main plus this unit", "the output of make")
REFUSED = MERGE_REQUEST.lost("the shard has uncommitted files on paths this unit's commits touch; commit them by explicit path first", "a.txt")

STUB = r'''#!/usr/bin/env python3
import json, os, sys
control = os.environ["STUB_CONTROL"]
with open(control) as f:
    plan = json.load(f)
args = sys.argv[1:]
item = args[args.index("--item") + 1]
with open(os.path.join(os.path.dirname(control), "calls"), "a") as f:
    f.write(" ".join(args) + "\n")
answer = plan.get(item, plan.get("*"))
if answer.get("raw") is not None:
    sys.stdout.write(answer["raw"])
    sys.exit(answer["exit"])
result = dict(answer["print"], item=item)
state = os.path.join(os.environ["STUB_ROOT"], "harness", "state")
with open(os.path.join(state, "merge-log.jsonl"), "a") as f:
    f.write(json.dumps(result) + "\n")
print(json.dumps(result, indent=1))
sys.exit(answer["exit"])
'''
ITEM_STUB = '''#!/usr/bin/env bash
echo "$@" >> "$(dirname "$STUB_CONTROL")/reverts"
echo "item: reverted 1 commits of $2"
exit "${REVERT_STATUS:-0}"
'''


class DaemonCase(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = os.path.join(self.tmp.name, "root")
        os.makedirs(os.path.join(self.root, "harness"))
        run = lambda *a, cwd=self.root: subprocess.run(["git"] + list(a), cwd=cwd, check=True, capture_output=True, env=GIT_ENV)
        run("init", "-q", "-b", "main")
        for name in ("merge-daemon", "step"):
            shutil.copy2(os.path.join(ROOT, "harness", name), os.path.join(self.root, "harness", name))
        with open(os.path.join(self.root, ".gitignore"), "w") as f:
            f.write("harness/state/\n.harness/\n")
        run("add", "-A")
        run("-c", "commit.gpgsign=false", "commit", "-q", "-m", "start")
        self.shard = os.path.join(self.tmp.name, "shard-0")
        run("worktree", "add", "-q", "-b", "shard-0", self.shard)
        for name, text in (("merge-request", STUB), ("item", ITEM_STUB)):
            path = os.path.join(self.shard, "harness", name)
            with open(path, "w") as f:
                f.write(text)
            os.chmod(path, 0o755)
        self.state = os.path.join(self.root, "harness", "state")
        os.makedirs(self.state, exist_ok=True)
        self.control = os.path.join(self.tmp.name, "control.json")
        self.env = dict(GIT_ENV, STUB_CONTROL=self.control, STUB_ROOT=self.root)
        self.plan({"*": {"print": MERGED, "exit": 0}})

    def tearDown(self):
        subprocess.run(["pkill", "-f", self.tmp.name], capture_output=True)
        self.tmp.cleanup()

    def plan(self, plan):
        with open(self.control, "w") as f:
            json.dump(plan, f)

    def daemon(self, *args, env=None):
        return subprocess.run([os.path.join(self.root, "harness", "merge-daemon")] + list(args), cwd=self.root, capture_output=True,
                              text=True, env=env or self.env, timeout=120)

    def enqueue(self, item, reviewers=1, area=None, baseline=False, after=None):
        request = {"item": item, "reviewers": reviewers, "area": area, "baseline": baseline, "shard": self.shard}
        if after is not None:
            request["after"] = after
        # The request is written directly, so that a test decides when a daemon runs.
        sys.path.insert(0, os.path.join(self.root, "harness"))
        daemon = load(os.path.join(self.root, "harness", "merge-daemon"), "nashi_merge_daemon_%d" % id(self))
        return daemon.enqueue(daemon.state_dir(), json.dumps(request))

    def result(self, request_id):
        proc = self.daemon("--result", request_id)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return json.loads(proc.stdout)

    def serve(self):
        proc = self.daemon()
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)

    def calls(self):
        path = os.path.join(self.tmp.name, "calls")
        if not os.path.exists(path):
            return []
        with open(path) as f:
            return f.read().splitlines()


class MergeDaemonTest(DaemonCase):
    def test_merged_is_merged(self):
        rid = self.enqueue("M4/unit", 2)
        self.serve()
        result = self.result(rid)
        self.assertEqual((result["status"], result["exitStatus"], result["item"], result["reviewers"]), ("merged", 0, "M4/unit", 2))
        self.assertEqual(self.calls(), ["--item M4/unit --reviewers 2 --json"])
        self.assertEqual(json.loads(self.daemon("--status").stdout)["pending"], [])

    def test_sendback_is_reverted_by_the_daemon(self):
        self.plan({"*": {"print": SENDBACK, "exit": 1}})
        rid = self.enqueue("M4/unit", 1, "Foundation/X")
        self.serve()
        result = self.result(rid)
        self.assertEqual((result["status"], result["reason"], result["detail"], result["reverted"]),
                         ("sendback", SENDBACK["reason"], SENDBACK["detail"], True))
        self.assertNotIn("revertProblem", result)
        self.assertEqual(self.calls(), ["--item M4/unit --reviewers 1 --area Foundation/X --json"])
        with open(os.path.join(self.tmp.name, "reverts")) as f:
            self.assertEqual(f.read().split(), ["revert", "M4/unit"])

    def test_a_revert_that_failed_says_what_clears_it(self):
        self.plan({"*": {"print": SENDBACK, "exit": 1}})
        rid = self.enqueue("M4/unit")
        proc = self.daemon(env=dict(self.env, REVERT_STATUS="1"))
        self.assertEqual(proc.returncode, 0)
        result = self.result(rid)
        self.assertEqual((result["status"], result["reverted"]), ("sendback", False))
        self.assertIn("Do not simply run it again", result["revertProblem"])
        self.assertIn("harness/item revert M4/unit", result["revertProblem"])

    def test_a_refusal_before_judging_is_refused_and_not_reverted(self):
        self.plan({"*": {"print": REFUSED, "exit": 1}})
        rid = self.enqueue("M4/unit", 1, "Foundation/X", True)
        self.serve()
        result = self.result(rid)
        self.assertEqual((result["status"], result["stage"], result["reason"]), ("refused", "merge", REFUSED["reason"]))
        self.assertNotIn("reverted", result)
        self.assertFalse(os.path.exists(os.path.join(self.tmp.name, "reverts")))
        self.assertEqual(self.calls(), ["--item M4/unit --reviewers 1 --area Foundation/X --baseline --json"])

    def test_what_contradicts_itself_or_prints_nothing_is_lost_and_kept(self):
        plan = {
            "M4/a": {"print": MERGED, "exit": 1},
            "M4/b": {"print": SENDBACK, "exit": 0},
            "M4/c": {"print": REFUSED, "exit": 0},
            "M4/d": {"print": dict(REFUSED, reason="no prefix"), "exit": 1},
            "M4/e": {"raw": "Traceback (most recent call last):\n", "exit": 1},
            "M4/f": {"print": dict(MERGED, judged=False), "exit": 0},
        }
        self.plan(plan)
        ids = {item: self.enqueue(item) for item in sorted(plan)}
        self.serve()
        for item, rid in ids.items():
            with self.subTest(item=item):
                result = self.result(rid)
                self.assertEqual((result["status"], result["stage"]), ("lost", "merge"))
                self.assertIn("harness/state/merge-log.jsonl", result["reason"])
                self.assertNotIn("reverted", result)
        self.assertIn("printed no result", self.result(ids["M4/e"])["reason"])
        self.assertIn("Traceback", self.result(ids["M4/e"])["detail"])
        self.assertFalse(os.path.exists(os.path.join(self.tmp.name, "reverts")))

    def test_requests_are_judged_in_the_order_they_were_queued(self):
        ids = [self.enqueue(item) for item in ("M4/z", "M4/a", "M4/m")]
        self.assertEqual(ids, ["000001-M4_z", "000002-M4_a", "000003-M4_m"])
        self.serve()
        self.assertEqual([call.split()[1] for call in self.calls()], ["M4/z", "M4/a", "M4/m"])

    def test_a_unit_already_queued_gets_the_same_request(self):
        first = self.enqueue("M4/unit")
        self.assertEqual(self.enqueue("M4/unit"), first)
        self.serve()
        self.assertEqual(len(self.calls()), 1)
        self.assertNotEqual(self.enqueue("M4/unit"), first, "a unit queued again after its result is a new request")

    def test_a_daemon_killed_during_a_merge_is_followed_by_one_that_reads_the_merge_log(self):
        rid = self.enqueue("M4/unit")
        log = os.path.join(self.state, "merge-log.jsonl")
        with open(log, "a") as f:
            f.write(json.dumps(dict(MERGED, item="M4/other")) + "\n")
        with open(os.path.join(self.state, "merge-queue", rid + ".running"), "w") as f:
            f.write("1\n")
        with open(log, "a") as f:
            f.write(json.dumps(dict(MERGED, item="M4/unit")) + "\n")
        self.serve()
        self.assertEqual(self.result(rid)["status"], "merged")
        self.assertEqual(self.calls(), [], "a unit the killed daemon's merge-request merged is not judged again")

    def test_a_killed_merge_without_a_log_line_is_lost(self):
        rid = self.enqueue("M4/unit")
        with open(os.path.join(self.state, "merge-queue", rid + ".running"), "w") as f:
            f.write("0\n")
        self.serve()
        result = self.result(rid)
        self.assertEqual(result["status"], "lost")
        self.assertIn("stopped", result["detail"])
        self.assertEqual(self.calls(), [])

    def test_a_second_daemon_exits_while_one_runs(self):
        import fcntl
        rid = self.enqueue("M4/unit")
        with open(os.path.join(self.state, "merge-daemon.lock"), "w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            self.serve()
            self.assertEqual(self.calls(), [])
            self.assertTrue(json.loads(self.daemon("--status").stdout)["running"])
        self.assertEqual(self.daemon("--result", rid).returncode, 3, "no result while the request waits")
        self.serve()
        self.assertEqual(self.result(rid)["status"], "merged")

    def test_a_request_after_others_is_judged_only_when_each_of_them_merged(self):
        # fuzz-loop's regression cases go to main only after every group (PROMPT_AMENDMENTS item 37 (d)).
        self.plan({"M4/fz-a": {"print": MERGED, "exit": 0}, "M4/fz-b": {"print": SENDBACK, "exit": 1}, "*": {"print": MERGED, "exit": 0}})
        a, b = self.enqueue("M4/fz-a"), self.enqueue("M4/fz-b")
        held = self.enqueue("M4/fz", after=[a, b])
        judged = self.enqueue("M4/fz2", after=[a])
        self.serve()
        result = self.result(held)
        self.assertEqual((result["status"], result["unmerged"], result["mergeResult"], result["item"]), ("groups-unmerged", [b], None, "M4/fz"))
        self.assertIn("harness/merge-request was not run", result["reason"])
        self.assertEqual(self.result(judged)["status"], "merged")
        self.assertEqual([call.split()[1] for call in self.calls()], ["M4/fz-a", "M4/fz-b", "M4/fz2"])
        self.assertEqual(json.loads(self.daemon("--status").stdout)["pending"], [])

    def test_a_request_after_one_without_a_result_is_not_judged(self):
        held = self.enqueue("M4/fz", after=["000000-M4_gone"])
        self.serve()
        self.assertEqual((self.result(held)["status"], self.result(held)["unmerged"]), ("groups-unmerged", ["000000-M4_gone"]))
        self.assertEqual(self.calls(), [])

    def test_a_request_that_cannot_be_used_is_refused_by_enqueue(self):
        for request in ({"item": "bad id", "reviewers": 1, "area": None, "baseline": False, "shard": self.shard},
                        {"item": "M4/u", "reviewers": 3, "area": None, "baseline": False, "shard": self.shard},
                        {"item": "M4/u", "reviewers": 1, "area": None, "baseline": True, "shard": self.shard},
                        {"item": "M4/u", "reviewers": 1, "area": None, "baseline": False, "shard": "relative"},
                        {"item": "M4/u", "reviewers": 1, "area": None, "baseline": False, "shard": self.shard, "after": "000001-M4_a"},
                        {"item": "M4/u", "reviewers": 1, "area": None, "baseline": False, "shard": self.shard, "after": ["bad"]}):
            with self.subTest(request=request):
                self.assertEqual(self.daemon("--enqueue", json.dumps(request)).returncode, 2)
        self.assertEqual(os.listdir(os.path.join(self.state, "merge-queue")), [])
        # A request can come only after requests queued before it.
        later = {"item": "M4/u", "reviewers": 1, "area": None, "baseline": False, "shard": self.shard, "after": ["000001-M4_v"]}
        proc = self.daemon("--enqueue", json.dumps(later))
        self.assertEqual(proc.returncode, 2)
        self.assertIn("not earlier", proc.stderr)
        self.assertEqual([n for n in os.listdir(os.path.join(self.state, "merge-queue")) if n != ".lock"], [])


class QueueMergeStepTest(DaemonCase):
    def step(self, *args):
        proc = subprocess.run([os.path.join(self.shard, "harness", "step")] + list(args), cwd=self.shard, capture_output=True,
                              text=True, env=self.env, timeout=60)
        return proc.returncode, json.loads(proc.stdout)

    def wait_for(self, request_id):
        path = os.path.join(self.state, "merge-results", request_id + ".json")
        for _ in range(300):
            if os.path.exists(path):
                with open(path) as f:
                    return json.load(f)
            time.sleep(0.1)
        self.fail("the daemon wrote no result for %s" % request_id)

    def test_the_step_queues_the_unit_and_a_daemon_judges_it(self):
        status, answer = self.step("queue-merge", "--item", "M4/unit", "--reviewers", "2", "--area", "Foundation/X")
        self.assertEqual(status, 0)
        self.assertEqual(answer, {"queued": True, "requestId": "000001-M4_unit"})
        result = self.wait_for(answer["requestId"])
        self.assertEqual((result["status"], result["shard"], result["area"]), ("merged", self.shard, "Foundation/X"))

    def test_the_step_refuses_what_merge_request_would_refuse_as_usage(self):
        # In the fields of the step's schema, so that a helper can return the line unchanged.
        for args in (("--baseline",), ("--reviewers-x",), ("--after", "1-x")):
            with self.subTest(args=args):
                status, answer = self.step("queue-merge", "--item", "M4/unit", "--reviewers", "1", *args)
                self.assertEqual(status, 2)
                self.assertEqual(sorted(answer), ["queued", "reason", "requestId"])
                self.assertEqual((answer["queued"], answer["requestId"]), (False, ""))
                self.assertIn("harness/step queue-merge: ", answer["reason"])
        status, answer = self.step("queue-merge", "--item", "M4/unit", "--reviewers", "3")
        self.assertEqual((status, answer["queued"], answer["requestId"]), (2, False, ""))
        queue = os.path.join(self.state, "merge-queue")
        self.assertFalse(os.path.exists(queue) and os.listdir(queue), "nothing was queued")

    def test_the_step_takes_the_area_filter_merge_request_takes(self):
        # A burndown group's area is the conformance filter, which may be a module alone.
        status, answer = self.step("queue-merge", "--item", "M4/unit", "--reviewers", "1", "--area", "Foundation")
        self.assertEqual((status, answer), (0, {"queued": True, "requestId": "000001-M4_unit"}))
        self.assertEqual(self.wait_for(answer["requestId"])["area"], "Foundation")

    def test_the_step_queues_after_the_requests_it_names(self):
        status, first = self.step("queue-merge", "--item", "M4/fz-a", "--reviewers", "1")
        self.assertEqual(self.wait_for(first["requestId"])["status"], "merged")
        status, answer = self.step("queue-merge", "--item", "M4/fz", "--reviewers", "1", "--after", first["requestId"] + ",000001-M4_x")
        self.assertEqual((status, answer), (0, {"queued": True, "requestId": "000002-M4_fz"}))
        result = self.wait_for(answer["requestId"])
        self.assertEqual((result["status"], result["unmerged"]), ("groups-unmerged", ["000001-M4_x"]))

    def test_without_a_daemon_in_the_root_worktree_nothing_is_queued(self):
        os.remove(os.path.join(self.root, "harness", "merge-daemon"))
        status, answer = self.step("queue-merge", "--item", "M4/unit", "--reviewers", "1")
        self.assertEqual((status, answer["queued"], answer["requestId"]), (0, False, ""))
        self.assertIn("merge-daemon", answer["reason"])


if __name__ == "__main__":
    unittest.main()
