# SPDX-License-Identifier: Apache-2.0
"""Drive the real Python flows with deterministic agent and command responses."""
import hashlib
import runpy
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))  # flow_common, as in run-flow


class Steps:
    refusal = None

    def __init__(self, path):
        self.path = Path(path)
        self.events = []
        self.sessions = set()
        self.implementers = 0
        self.rounds = {}
        self.kept_records = {}
        self.probe_recordings = {}
        self._scratch = None

    import flow_common as common

    _driver = runpy.run_path(str(Path(__file__).resolve().parents[1] / "run-flow"))["Driver"]
    task_input = _driver.task_input
    task_history = _driver.task_history

    def save_task_input(self, *args, **kwargs):
        if self._scratch is None:
            self._scratch = tempfile.TemporaryDirectory()
            self.state_dir = Path(self._scratch.name)
        return self._driver.save_task_input(self, *args, **kwargs)

    def run(self, args):
        self.sessions.clear()
        self.disputes = {}
        result = runpy.run_path(str(self.path))["flow"](args, self)
        return {"events": self.events, "result": result}

    def phase(self, title, *, directory=None):
        pass

    def note_goal(self, directory, item, goal, kept):
        pass

    def probe_counts(self, directory, item):
        return 0, 0

    def review_rounds(self, item):
        return self.rounds.get(item, 0)

    def count_review(self, item):
        self.rounds[item] = self.review_rounds(item) + 1

    def reset_review_rounds(self, item):
        self.rounds.pop(item, None)

    def kept_disputes(self, item):
        return self.kept_records.get(item, [])

    def keep_disputes(self, item, disputes):
        self.kept_records[item] = [list(entry) for entry in disputes]

    def drop_disputes(self, item):
        self.kept_records.pop(item, None)

    def kept_probe_recordings(self, item, goal):
        return self.probe_recordings.get((item, goal), [])

    def keep_probe_recordings(self, item, goal, exchanges):
        self.probe_recordings[item, goal] = exchanges

    def changed_probe_areas(self, directory, before, areas):
        return []

    def new_probe_goldens(self, directory, after, areas):
        return False

    def keep_clashes(self, clashes):
        raise AssertionError("no landing of these cases waits")

    def drop_clashes(self, item):
        pass

    def drop_root_wait(self, item):
        pass

    def running_declarations(self):
        return ""

    def review_state(self, directory):
        return self.branch_tip(directory), "tree", "changes"

    def kept_branch(self, slug):
        return False

    def prepare_resume(self, directory, kept):
        pass

    def resume_from(self, directory, kept):
        return ("Spec and probes" if self.path.stem == "area" else "Work"), {}

    def repaired_start(self):
        pass

    def completed(self, phase, directory, points, work_result):
        pass

    def landing_overfits(self, judge):
        return set()

    def app_recording_requested(self, directory, slug):
        return False

    def private_scenarios_named(self, slug):
        return False

    def overfit_check(self, directory, item):
        return False

    def branch_changes(self, directory, paths):
        return False

    def branch_tip(self, directory):
        return "unchanged"

    def behind_main(self, directory):
        return False

    def main_tip(self, directory):
        return "main"

    def names_holdout(self, directory, text):
        return False

    def parallel(self, *tasks):
        return [task() for task in tasks]

    def workflow(self, name, args):
        self.events.append(dict(type="workflow", name=name))
        return self.follow(name, args)

    def follow(self, name, args):
        return runpy.run_path(str(self.path.with_name(name + ".py")))["flow"](args, self)

    def agent(self, role, prompt, phase, label, schema=None, *, validate=None, fresh_task=None, sealed=False):
        mode = "fresh"
        if role == "nashi-reviewer":
            self.sessions.discard(role)
        if fresh_task is not None:
            if role in self.sessions:
                mode = "continued"
            else:
                prompt = fresh_task
                self.sessions.add(role)
        self.events.append(dict(type=role, prompt=prompt, mode=mode, handoff=fresh_task))
        answer = self.answer(role, prompt)
        # run-flow validates every answer; fix.py checks the reviewer's findings file there.
        if role == "nashi-reviewer" and validate and (problem := validate(answer)):
            raise AssertionError(f"{role}: {problem}")
        return answer

    def answer(self, role, prompt):
        if role == "nashi-probe-author":
            return {"summary": "s", "areas": ["Foundation/NSSet"]}
        if role == "nashi-implementer":
            self.implementers += 1
            return {"summary": "s", "probeFindings": ["a probe is wrong"] if self.implementers == 1 else []}
        if role == "nashi-reviewer":
            return {"findings": []}
        if role == "nashi-spec-author":
            return "done"
        raise AssertionError(role)

    def finding_fingerprint(self, finding):
        from flow_common import finding_fingerprint

        return finding_fingerprint(finding, hashlib.sha256)

    def shell(self, name, directory, command, phase, *, capture=False):
        self.events.append(dict(type="nashi-runner", command=command, dir=directory))
        return self.command(directory, command)

    def command(self, directory, command):
        if command == "../../harness/findings-holdout 09612b07b5ecb5a5":
            return dict(exit=0, json='{"count":0,"digest":"09612b07b5ecb5a5","holdout":[]}', tail="")
        if command.startswith("harness/preland-lints "):
            reply = '{"status":"passed","output":"lints.out"}'
            return dict(exit=0, json=reply, output=reply, tail=reply)
        if command.startswith("harness/land "):
            return dict(exit=0, json='{"status":"merged","commit":"abc"}', tail="")
        return dict(exit=0, json="", tail="")
