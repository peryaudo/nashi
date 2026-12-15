#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/profiler restarts, dispatcher status and totals, run by `make check`.
The HTTP tests run a temporary copy with an isolated home. The totals use the worker
sessions harness/agent-run starts (Claude Code's transcripts and Codex's rollout files) and the
commands harness/run-flow runs itself (its log), each from files written here in the shape the
programs write them (the Codex lines are cut from a rollout of codex-cli 0.177.1)."""
import importlib.util
import json
import os
import re
import select
import signal
import socket
import subprocess
import sys
import tempfile
import time
import unittest
from http.client import HTTPConnection
from importlib.machinery import SourceFileLoader
from pathlib import Path
from unittest.mock import patch

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ITEM = "Foundation/Demo"


def load():
    loader = SourceFileLoader("nashi_profiler", os.path.join(ROOT, "tools", "profiler"))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("nashi_profiler", loader))
    loader.exec_module(module)
    return module


def stamp(second):
    return "2026-12-12T20:%02d:%02d.000Z" % divmod(second, 60)


def write(path, lines):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.writelines((line if isinstance(line, str) else json.dumps(line)) + "\n" for line in lines)


def rollout(cwd, task, model="gpt-6.3-astra"):
    """A Codex session: the task at 0 s, a request ending at 10 s that calls a build until 70 s, a
    request ending at 80 s with the answer."""
    usage = lambda n: {"input_tokens": 1000 * n, "cached_input_tokens": 600 * n, "cache_write_input_tokens": 0,
                       "output_tokens": 50 * n, "reasoning_output_tokens": 0, "total_tokens": 1050 * n}
    return [
        {"timestamp": stamp(0), "type": "session_meta", "payload": {"id": "s1", "cwd": cwd}},
        {"timestamp": stamp(0), "type": "response_item", "payload": {"type": "message", "role": "developer", "content": [{"type": "input_text", "text": "rules"}]}},
        {"timestamp": stamp(0), "type": "response_item", "payload": {"type": "message", "role": "user", "content": [{"type": "input_text", "text": task}]}},
        {"timestamp": stamp(10), "type": "response_item", "payload": {"type": "custom_tool_call", "call_id": "c1", "name": "exec",
                                                                       "input": "text(await tools.exec_command({cmd:\"make build\"}))\n"}},
        {"timestamp": stamp(10), "type": "token_usage_record", "payload": {"response_id": "r1", "model": model, "usage": usage(1)}},
        {"timestamp": stamp(70), "type": "response_item", "payload": {"type": "custom_tool_call_output", "call_id": "c1", "output": []}},
        {"timestamp": stamp(70), "type": "event_msg", "payload": {"type": "token_count", "info": {}}},
        {"timestamp": stamp(80), "type": "response_item", "payload": {"type": "message", "role": "assistant", "content": []}},
        {"timestamp": stamp(80), "type": "token_usage_record", "payload": {"response_id": "r2", "model": model, "usage": usage(2)}},
        {"timestamp": stamp(80), "type": "event_msg", "payload": {"type": "task_complete"}},
    ]


TASK = "You work in the Nashi repository.\n\n# Your role (nashi-implementer)\n\nImplement.\n\n# Task\n\nDo the item.\nITEM: %s\n" % ITEM


class ScriptPath(unittest.TestCase):
    def test_only_the_script_path_resolving_to_a_regular_file_is_read(self):
        module = load()
        server = object.__new__(module.ProfilerServer)
        with tempfile.TemporaryDirectory() as root:
            script = module.SCRIPT = Path(root) / "profiler"
            for name in (".profiler", "Profiler", "profiler.new"):
                (Path(root) / name).write_text("pass")
            with patch.object(Path, "read_bytes", autospec=True, return_value=b"pass") as read:
                with patch.object(module.time, "monotonic", side_effect=range(5)):
                    server.service_actions()
                    script.mkdir()
                    server.service_actions()
                    script.rmdir()
                    os.mkfifo(script)
                    server.service_actions()
                    script.unlink()
                    script.symlink_to("missing")
                    server.service_actions()
                    read.assert_not_called()
                    script.unlink()
                    script.symlink_to("profiler.new")
                    server.service_actions()
                    read.assert_called_once_with(script)


class LiveServer(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        home = self.home = Path(tmp.name)
        self.script = home / "repo/tools/profiler"
        self.script.parent.mkdir(parents=True)
        self.source = (Path(ROOT) / "tools/profiler").read_text()
        self.script.write_text(self.source)
        self.host = "127.0.0.1"
        with socket.socket() as sock:
            sock.bind((self.host, 0))
            self.port = sock.getsockname()[1]
        self.argv = [str(self.script), "--host", self.host, "--port", str(self.port)]
        for name in ("projects", "codex", "state"):
            directory = home / (name + " data")
            directory.mkdir()
            self.argv.extend(["--" + name + "-dir", str(directory)])

    def start_server(self):
        self.server = subprocess.Popen([sys.executable, *self.argv], cwd=self.home, env=dict(os.environ, HOME=str(self.home)),
                                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT, bufsize=0)
        self.addCleanup(self.server.stdout.close)
        self.addCleanup(self.stop)
        self.banner = f"profiler: http://{self.host}:{self.port}/"
        self.assertEqual(self.log_line(), self.banner)

    def stop(self):
        self.server.terminate()
        self.assertEqual(self.server.wait(timeout=5), -signal.SIGTERM)

    def log_line(self):
        ready, _, _ = select.select([self.server.stdout], [], [], 10)
        self.assertTrue(ready, "profiler did not report the edit")
        return self.server.stdout.readline().decode().rstrip()

    def get(self, path):
        connection = HTTPConnection(self.host, self.port, timeout=3)
        try:
            connection.request("GET", path)
            response = connection.getresponse()
            self.assertEqual(response.status, 200)
            return response.read().decode()
        finally:
            connection.close()

    def run_page(self, page, data, browser):
        script = page.split("<script>", 1)[1].split("</script>", 1)[0]
        return subprocess.run(["gjs", "-c", browser + script, data], text=True,
                              stdout=subprocess.PIPE, check=True, timeout=5).stdout.splitlines()


class Restart(LiveServer):
    def setUp(self):
        super().setUp()
        self.start_server()
        self.page, self.version = self.served()

    def served(self):
        page = self.get("/")
        version = json.loads(self.get("/api/data"))["version"]
        self.assertTrue(version)
        return page, version

    def page_action(self, page):
        # Run the page's first poll with the response the live server now gives it.
        browser = """
const data=JSON.parse(ARGV[0]);
const document={addEventListener(){},getElementById(){return {}}};
const fetch=async path=>({json:async()=>path==="/api/data"?data:null});
const location={reload(){print("reload")}};
const setTimeout=()=>print("poll");
"""
        return self.run_page(page, self.get("/api/data"), browser)

    def install_update(self):
        # Make the new page identify the process that actually serves it.
        updated = self.source.replace("    main()\n", '    PAGE += json.dumps([os.getpid(), sys.argv])\n    main()\n')
        replacement = self.script.with_suffix(".new")
        replacement.write_text(updated)
        replacement.replace(self.script)
        self.assertEqual(self.log_line(), self.banner)
        page, version = self.served()
        self.assertNotEqual(version, self.version)
        self.assertEqual(json.loads(page.splitlines()[-1]), [self.server.pid, self.argv])
        self.assertIsNone(self.server.poll())
        return page

    def test_new_code_runs_on_the_same_port_with_the_same_pid_and_arguments(self):
        updated = self.install_update()
        self.assertEqual(self.page_action(self.page), ["reload"])
        self.assertEqual(self.page_action(updated), ["poll"])

    def test_syntax_error_keeps_the_old_page_and_version_until_the_next_edit(self):
        self.script.write_text(self.source + "if :\n")
        self.assertRegex(self.log_line(), r"^profiler: keeping current code: invalid syntax ")
        self.assertEqual(self.served(), (self.page, self.version))
        self.install_update()


class CacheExpiry(LiveServer):
    def transcript(self, agent, role, gap):
        start = int(time.time()) - 600
        command = "echo prior-command-" + agent
        lines = [{"type": "agent-setting", "agentSetting": "nashi-" + role}]
        for i, at in enumerate((start, start + gap)):
            timestamp = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(at))
            content = [{"type": "tool_use", "name": "Bash", "id": agent, "input": {"command": command}}] if i == 0 else []
            lines.extend([
                {"type": "user", "timestamp": timestamp, "message": {"content": TASK}},
                {"type": "assistant", "timestamp": timestamp, "message": {
                    "id": f"{agent}-{i}", "model": "claude-opus-5-5", "content": content}},
            ])
        write(self.home / "projects data" / (agent + ".jsonl"), lines)
        return {"at": start + gap, "agent": agent, "role": "nashi-" + role, "gap": gap,
                "command": command, "model": "claude-opus-5-5"}

    def assert_summary(self, events, expected):
        self.start_server()
        data = self.get("/api/data")
        [loop] = json.loads(data)["loops"]
        self.assertEqual(loop["name"], ITEM)
        self.assertCountEqual(loop["expiries"], events)
        browser = """
const data=JSON.parse(ARGV[0]), loops={};
const document={addEventListener(){},getElementById(id){return id==="loops"?loops:{}}};
const fetch=async path=>({json:async()=>path==="/api/data"?data:null});
const setTimeout=()=>print(JSON.stringify(loops.innerHTML));
"""
        [rendered] = self.run_page(self.get("/"), data, browser)
        html = json.loads(rendered)
        self.assertIn(f'<span class="name">{ITEM}</span>', html)
        self.assertEqual(re.findall(r"cache expiry: ([^<]*)", html), expected)
        self.assertNotIn("cache expiries", html)
        for event in events:
            self.assertNotIn(event["agent"], html)
            self.assertNotIn(event["command"], html)
        self.assertNotIn(" waited ", html)

    def test_cache_expiries_are_one_line_with_counts_for_several_roles(self):
        events = [self.transcript("session-a", "probe-author", 301),
                  self.transcript("session-b", "implementer", 302),
                  self.transcript("session-c", "implementer", 303)]
        self.transcript("session-d", "reviewer", 300)
        self.assert_summary(events, ["implementer 2, probe-author 1"])

    def test_cache_expiry_is_one_line_for_one_role(self):
        event = self.transcript("session-a", "implementer", 301)
        self.assert_summary([event], ["implementer 1"])

    def test_no_cache_expiry_line_when_nothing_expired(self):
        self.transcript("session-a", "implementer", 300)
        self.assert_summary([], [])


class HarnessMonitor(LiveServer):
    def test_monitor_transcript_has_its_own_api_totals_and_colored_row(self):
        start = int(time.time()) - 600
        for session, role in (("watch-1", "nashi-harness-monitor"), ("watch-2", "nashi-harness-monitor"),
                              ("plan", "nashi-planner"), ("console", "nashi-console")):
            write(self.home / "projects data" / (session + ".jsonl"), [
                {"type": "agent-setting", "agentSetting": role, "sessionId": session},
                {"type": "user", "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(start)),
                 "message": {"role": "user", "content": "Read the latest dispatcher status."}},
                {"type": "assistant", "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(start + 7)),
                 "message": {"id": session, "model": "claude-fable-5-2", "content": [],
                             "usage": {"input_tokens": 1000, "output_tokens": 100,
                                       "cache_read_input_tokens": 500, "cache_creation_input_tokens": 200}}},
            ])
        self.start_server()
        raw = self.get("/api/data")
        data = json.loads(raw)
        self.assertEqual(data["loops"], [])
        self.assertEqual(data["planner"]["by_role"], {"nashi-planner": 7})
        self.assertEqual(data["console"]["by_role"], {"console": 7})
        monitor = data["harness_monitor"]
        self.assertEqual(monitor["by_role"], {"nashi-harness-monitor": 14})
        self.assertEqual(monitor["models"], {"fable": {
            "requests": 2, "expiries": 0, "input_tokens": 2000, "output_tokens": 200,
            "cache_read_input_tokens": 1000, "cache_creation_input_tokens": 400,
            "cache_creation_1h_tokens": 0,
        }})
        self.assertEqual(monitor["role_cost"], {"nashi-harness-monitor": {
            "input": 0.016, "output": 0.008, "cache_read": 0.0002, "cache_write": 0.004, "unpriced": 0,
        }})
        browser = """
const data=JSON.parse(ARGV[0]), total={};
const document={addEventListener(){},getElementById(id){return id==="total"?total:{}}};
const fetch=async path=>({json:async()=>path==="/api/data"?data:null});
const setTimeout=()=>print(JSON.stringify(total.innerHTML));
"""
        [rendered] = self.run_page(self.get("/"), raw, browser)
        html = json.loads(rendered)
        rows = html.split('<div class="row">')[1:]
        self.assertEqual(len(rows), 4)
        self.assertIn('<span class="name">harness monitor (started by the dispatcher)</span>', rows[2])
        self.assertIn('fill="#8f63b8"><title>harness-monitor: 14 s (100.0%)</title>', rows[2])


class DispatcherStatus(LiveServer):
    # harness/dispatch-status.md, version 1
    answer = {
        "dispatcher": {"pid": 712, "paused": True},
        "load": {"cpu_busy": 3.2, "mem_available_gib": 12, "items": 1, "room": False},
        "runs": [{"item": 'A/<b>&"', "flow": "fix&", "minutes": 7, "phase": "<script>",
                  "alive": False, "ended_unrecorded": True, "last": "private log"},
                 {"item": "B/Live", "flow": "area", "minutes": 12, "phase": "Build",
                  "alive": True, "ended_unrecorded": False, "last": ""}],
        "runnable": ["C/<next>", "D/Foo"], "held": {"E/&": "13:45", "F/Bar": "until released"},
        "stuck": ["one", "two"], "planner_inbox": 3, "events": [{"event": "private event"}],
    }

    def start_with(self, body):
        command = self.script.with_name("dispatch")
        self.calls = command.with_name("calls")
        command.write_text("""#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, sys, time
from pathlib import Path
with Path(__file__).with_name("calls").open("a") as f:
    print(json.dumps(sys.argv[1:]), file=f)
""" + body)
        command.chmod(0o755)
        self.start_server()

    def data(self):
        return json.loads(self.get("/api/data"))

    def reply(self, timeout=5, previous=None):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            data = self.data()
            sample = data["dispatch_status"]
            if sample != previous:
                self.assertTrue(0 < sample["at"] <= data["now"])
                self.assertEqual(self.calls.read_text().splitlines(), ['["status", "--json"]'] * (2 if previous else 1))
                return data
            time.sleep(0.05)
        self.fail("no dispatcher status")

    def render(self, data):
        page = self.get("/")
        self.assertLess(page.index("<h2>Machine utilization"), page.index("<h2>Dispatcher status</h2>"))
        self.assertLess(page.index("<h2>Dispatcher status</h2>"), page.index("<h2>Totals</h2>"))
        self.assertIn('id="dispatch-status"', page)
        browser = """
const data=JSON.parse(ARGV[0]), section={};
const document={addEventListener(){},getElementById(id){return id==="dispatch-status"?section:{}}};
let polls=0;
const fetch=async path=>({json:async()=>path!=="/api/data"?null:polls?data:{...data,dispatch_status:null}});
const setTimeout=next=>{print(JSON.stringify(section.innerHTML));if(++polls===1)next()};
"""
        waiting, html = self.run_page(page, json.dumps(data), browser)
        self.assertEqual(json.loads(waiting), "Waiting for dispatcher status…")
        return json.loads(html)

    def test_page_uses_command_answer_and_escapes_it(self):
        self.start_with(f"print({json.dumps(self.answer)!r})")
        data = self.reply()
        sample = data["dispatch_status"]
        expected = dict(self.answer, stuck_count=2, runs=[
            {k: r[k] for k in ("item", "flow", "minutes", "phase", "alive")} for r in self.answer["runs"]])
        del expected["events"], expected["stuck"]
        self.assertEqual(sample["status"], expected)
        self.assertEqual(self.data()["dispatch_status"], sample)
        html = self.render(dict(data, now=sample["at"] + 17))
        for part in ('<span class="dim"> · updated 17 s ago</span>', "<strong>running (pid 712), paused</strong>",
                     "<div>Load: CPU 3.2% busy · 12 GiB available · items: 1 · room: no</div>",
                     "<table>", "<th>Item</th><th>Flow</th><th>Minutes</th><th>Phase</th>",
                     "<tr><td>A/&lt;b&gt;&amp;&quot;</td><td>fix&amp;</td><td>7</td><td>&lt;script&gt; "
                     '<span class="red">(ended, not yet recorded)</span></td></tr>',
                     "<tr><td>B/Live</td><td>area</td><td>12</td><td>Build</td></tr>",
                     "<div>Runnable: C/&lt;next&gt;, D/Foo</div>", "<div>Held: E/&amp; (13:45), F/Bar (until released)</div>",
                     "<div>Stuck: 2 · Planner inbox: 3</div>"):
            self.assertIn(part, html)
        self.assertEqual(html.count("ended, not yet recorded"), 1)
        self.assertNotIn("<script>", html)

    def test_loop_cgroup_stays_out_of_the_page_snapshot(self):
        answer = dict(self.answer, dispatcher=dict(self.answer["dispatcher"], cgroup="/user.slice/nashi.slice/run-1.scope"))
        self.assertEqual(load().parse_dispatch_status(json.dumps(answer))["dispatcher"], self.answer["dispatcher"])

    def test_stopped_dispatcher_still_shows_its_queue(self):
        answer = dict(self.answer, dispatcher={"pid": None, "paused": False}, runs=[], load={})
        self.start_with(f"print({json.dumps(answer)!r})")
        html = self.render(self.reply())
        self.assertIn('<span class="red">NOT running</span>', html)
        self.assertIn('<span class="red">Load unavailable</span>', html)
        self.assertIn("Runs: none</div>", html)
        self.assertIn("Runnable: C/&lt;next&gt;, D/Foo</div>", html)

    def test_failed_command_carries_exit_and_escaped_diagnostic(self):
        self.start_with('print("bad <queue>", file=sys.stderr)\nsys.exit(9)')
        data = self.reply()
        self.assertEqual(data["dispatch_status"]["error"], "dispatch status exited 9: bad <queue>")
        self.assertIn('<span class="red">dispatch status exited 9: bad &lt;queue&gt;</span>', self.render(data))

    def test_slow_command_runs_once_without_blocking_requests_and_times_out(self):
        self.start_with(f"""
if len(Path(__file__).with_name("calls").read_text().splitlines()) == 1:
    time.sleep(30)
print({json.dumps(self.answer)!r})
""")
        deadline = time.monotonic() + 5
        while not self.calls.exists() and time.monotonic() < deadline:
            time.sleep(0.02)
        self.assertTrue(self.calls.exists(), "no sample started before the first request")
        start = time.monotonic()
        for _ in range(8):
            self.assertIsNone(self.data()["dispatch_status"])
        self.assertLess(time.monotonic() - start, 2)
        data = self.reply(timeout=15)
        failed = data["dispatch_status"]
        self.assertEqual(failed["error"], "dispatch status timed out after 10 s")
        self.assertIn('<span class="red">dispatch status timed out after 10 s</span>', self.render(data))
        updated = self.reply(timeout=9, previous=failed)["dispatch_status"]
        self.assertGreaterEqual(updated["at"] - failed["at"], 5)
        self.assertEqual(updated["status"]["dispatcher"], self.answer["dispatcher"])

    def test_malformed_answer_is_a_failure(self):
        self.start_with("""print('{"dispatcher": {}, "dispatcher": {}}')""")
        data = self.reply()
        self.assertEqual(data["dispatch_status"]["error"], "duplicate key in dispatch status")
        self.assertIn('<span class="red">duplicate key in dispatch status</span>', self.render(data))

    def test_invalid_status_fields_are_rejected(self):
        parse = load().parse_dispatch_status
        for answer in ({}, dict(self.answer, runs=[{}]), dict(self.answer, held=[]),
                       dict(self.answer, dispatcher={"pid": 0, "paused": False}),
                       dict(self.answer, planner_inbox=True), dict(self.answer, planner_inbox=-1),
                       dict(self.answer, planner_inbox=2**53)):
            with self.subTest(answer=answer), self.assertRaises(ValueError):
                parse(json.dumps(answer))
        for key, value in (("cpu_busy", float("nan")), ("cpu_busy", 101), ("mem_available_gib", float("inf")),
                           ("mem_available_gib", -1), ("items", -1), ("room", 1)):
            with self.subTest(key=key, value=value), self.assertRaises(ValueError):
                parse(json.dumps(dict(self.answer, load={**self.answer["load"], key: value})))

    def test_only_exact_executable_or_symlink_to_it_can_supply_status(self):
        module = load()
        module.ROOT = self.script.parents[1]
        command = self.script.with_name("dispatch")
        for name in (".dispatch", "Dispatch"):
            other = command.with_name(name)
            other.write_text(f"#!/bin/sh\n# SPDX-License-Identifier: Apache-2.0\necho '{json.dumps(self.answer)}'\n")
            other.chmod(0o755)
        for kind in ("missing", "directory", "fifo", "broken link", "non-executable"):
            with self.subTest(kind=kind):
                if kind == "directory":
                    command.mkdir()
                elif kind == "fifo":
                    os.mkfifo(command)
                elif kind == "broken link":
                    command.symlink_to("missing")
                elif kind == "non-executable":
                    command.touch()
                with self.assertRaises(OSError):
                    module.dispatch_status(self.home)
                if command.is_dir():
                    command.rmdir()
                else:
                    command.unlink(missing_ok=True)
        command.symlink_to("Dispatch")
        self.assertEqual(module.dispatch_status(self.home)["dispatcher"], self.answer["dispatcher"])


class Sources(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.realpath(self.tmp.name)
        self.module = load()
        self.module.ROOT = os.path.join(self.root, "repo")
        os.makedirs(self.module.ROOT)
        self.projects, self.codex, self.state = (os.path.join(self.root, name) for name in ("projects", "codex", "state"))
        for directory in (self.projects, self.codex, self.state):
            os.makedirs(directory)

    def data(self, now=None):
        profiler = object.__new__(self.module.Profiler)
        profiler.projects, profiler.codex, profiler.state = self.projects, self.codex, self.state
        profiler.agents, profiler.owners = {}, {}
        profiler.lock = __import__("threading").Lock()
        profiler.machine = type("Machine", (), {"average": lambda self, a, b: None, "series": lambda self: []})()
        if now is None:
            now = self.module.epoch(stamp(1200))
        with patch.object(self.module.time, "time", return_value=now):
            return profiler.data()

    def loop(self):
        loops = self.data()["loops"]
        self.assertEqual([l["name"] for l in loops], [ITEM])
        return loops[0]

    def test_a_codex_session_of_a_role_is_counted_in_its_items_loop(self):
        write(os.path.join(self.codex, "2026/12/12/rollout-a.jsonl"), rollout(self.module.ROOT, TASK))
        loop = self.loop()
        self.assertEqual(loop["times"]["llm"], 20)      # 0-10 s and 70-80 s
        self.assertEqual(loop["times"]["build"], 60)    # make build, 10-70 s
        self.assertEqual(loop["by_role"], {"nashi-implementer": 80})
        row = loop["models"]["astra"]
        self.assertEqual(row["requests"], 2)
        self.assertEqual((row["input_tokens"], row["cache_read_input_tokens"], row["output_tokens"], row["cache_creation_input_tokens"]),
                         (1200, 1800, 150, 0))
        self.assertEqual(loop["expiries"], [])
        # OpenAI's list prices of gpt-6.3-astra: $8 input, $0.40 cached input, $40 output per million.
        cost = loop["by_cost"]["astra"]
        self.assertAlmostEqual(cost["input"], 1200 * 8.0 / 1e6)
        self.assertAlmostEqual(cost["cache_read"], 1800 * 0.40 / 1e6)
        self.assertAlmostEqual(cost["output"], 150 * 40.0 / 1e6)
        self.assertEqual((cost["cache_write"], cost["unpriced"]), (0, 0))

    def test_loop_ending_before_the_window_disappears_from_list_and_totals(self):
        write(os.path.join(self.codex, "rollout-a.jsonl"), rollout(self.module.ROOT, TASK))
        boundary = self.module.epoch(stamp(80)) + 86400
        self.assertEqual([loop["name"] for loop in self.data(now=boundary)["loops"]], [ITEM])
        data = self.data(now=boundary + 1)
        self.assertEqual(data["loops"], [])
        total = data["total"]
        self.assertEqual(total["wall"], 0)
        self.assertEqual(total["times"], dict.fromkeys(self.module.CATS, 0))
        for field in ("by_role", "models", "by_cost", "role_cost"):
            self.assertEqual(total[field], {})

    def test_loop_crossing_the_window_adds_only_its_last_part_to_totals(self):
        write(os.path.join(self.codex, "rollout-a.jsonl"), rollout(self.module.ROOT, TASK))
        data = self.data(now=self.module.epoch(stamp(40)) + 86400)
        self.assertEqual([loop["name"] for loop in data["loops"]], [ITEM])
        loop = data["loops"][0]
        self.assertFalse(loop["running"])
        self.assertEqual((loop["start"], loop["wall"]), (self.module.epoch(stamp(0)), 80))
        total = data["total"]
        self.assertEqual(total["name"], "loops (last 24 hours)")
        self.assertEqual(total["wall"], 40)
        self.assertEqual(total["by_role"], {"nashi-implementer": 40})
        self.assertEqual((total["times"]["build"], total["times"]["llm"]), (30, 10))
        row = total["models"]["astra"]
        self.assertEqual((row["requests"], row["input_tokens"], row["cache_read_input_tokens"], row["output_tokens"]),
                         (1, 800, 1200, 100))
        cost = total["by_cost"]["astra"]
        self.assertAlmostEqual(cost["input"], 800 * 8.0 / 1e6)
        self.assertAlmostEqual(cost["cache_read"], 1200 * 0.40 / 1e6)
        self.assertAlmostEqual(cost["output"], 100 * 40.0 / 1e6)
        self.assertEqual(total["role_cost"], {"nashi-implementer": cost})

    def test_running_loop_is_listed_and_counts_an_open_command_until_now(self):
        write(os.path.join(self.state, "runs/Foundation_Demo/log"), [
            "%s run fix %s" % (stamp(0), json.dumps({"id": ITEM})),
            "%s shell start [.] make build" % stamp(10),
        ])
        data = self.data(now=self.module.epoch(stamp(30)))
        self.assertEqual([loop["name"] for loop in data["loops"]], [ITEM])
        self.assertTrue(data["loops"][0]["running"])
        self.assertEqual(data["total"]["times"]["build"], 20)
        self.assertEqual(data["total"]["wall"], 30)

    def test_all_loops_in_the_window_are_listed_and_counted(self):
        for i in range(101):
            name = "item-%d" % i
            write(os.path.join(self.state, "runs", name, "log"), [
                "%s run fix %s" % (stamp(i), json.dumps({"id": name})),
                "%s shell start [.] make build" % stamp(i),
                "%s shell end 1s exit 0 [.] make build" % stamp(i + 1),
            ])
        data = self.data()
        self.assertEqual([loop["name"] for loop in data["loops"]], ["item-%d" % i for i in reversed(range(101))])
        self.assertEqual(data["total"]["times"]["build"], 101)
        self.assertEqual(data["total"]["wall"], 101)

    def test_a_request_above_272k_input_tokens_is_billed_at_the_long_context_row(self):
        lines = rollout(self.module.ROOT, TASK)
        lines[4]["payload"]["usage"].update(input_tokens=300_000, cached_input_tokens=100_000, cache_write_input_tokens=10_000, output_tokens=1000)
        write(os.path.join(self.codex, "rollout-a.jsonl"), lines[:6])
        cost = self.loop()["by_cost"]["astra"]
        self.assertAlmostEqual(cost["input"], 190_000 * 16.0 / 1e6)
        self.assertAlmostEqual(cost["cache_read"], 100_000 * 0.80 / 1e6)
        self.assertAlmostEqual(cost["cache_write"], 10_000 * 20.0 / 1e6)
        self.assertAlmostEqual(cost["output"], 1000 * 60.0 / 1e6)

    def test_a_model_without_a_listed_price_is_counted_as_unpriced(self):
        write(os.path.join(self.codex, "rollout-a.jsonl"), rollout(self.module.ROOT, TASK, model="gpt-9-nova"))
        self.assertEqual(self.loop()["by_cost"]["other"]["unpriced"], 2)

    def test_codex_sessions_of_other_places_and_without_a_role_are_left_out(self):
        write(os.path.join(self.codex, "rollout-elsewhere.jsonl"), rollout(os.path.join(self.root, "other"), TASK))
        write(os.path.join(self.codex, "rollout-by-hand.jsonl"), rollout(self.module.ROOT, "fix the thing\nITEM: %s\n" % ITEM))
        write(os.path.join(self.codex, "rollout-no-item.jsonl"), rollout(self.module.ROOT, "# Your role (nashi-implementer)\n\ndo it\n"))
        write(os.path.join(self.codex, "notes.jsonl"), rollout(self.module.ROOT, TASK))
        self.assertEqual(self.data()["loops"], [])

    def test_a_request_is_counted_once_however_often_the_file_is_read(self):
        path = os.path.join(self.codex, "rollout-a.jsonl")
        lines = rollout(self.module.ROOT, TASK)
        write(path, lines + [lines[4]])  # the first request's record, repeated
        self.assertEqual(self.loop()["models"]["astra"]["requests"], 2)

    def test_flow_commands_count_toward_categories_and_wall_time_but_only_agents_have_roles(self):
        args = json.dumps({"id": ITEM, "kind": "fix", "goal": "g", "milestone": 4})
        land = "harness/land %s" % ITEM
        write(os.path.join(self.state, "runs/Foundation_Demo/log"), [
            "%s run fix %s" % (stamp(0), args),
            "%s phase Start" % stamp(0),
            "%s shell start [.] bash -c 'cd \"$(harness/item start %s)\" && make build'" % (stamp(0), ITEM),
            "%s shell end 100s exit 0 [.] bash -c 'cd \"$(harness/item start %s)\" && make build'" % (stamp(100), ITEM),
            "%s agent implementer start" % stamp(100),
            "%s agent implementer end 100s ok" % stamp(200),
            "%s shell start [.worktrees/Foundation_Demo] harness/oracle-request --area %s" % (stamp(200), ITEM),
            "%s shell end 50s exit 0 [.worktrees/Foundation_Demo] harness/oracle-request --area %s" % (stamp(250), ITEM),
            "%s shell start [.] %s" % (stamp(300), land),
            "%s land %s" % (stamp(700), json.dumps({"build_s": 100, "unit_s": 200, "lint_s": 50, "probes_s": 50})),
            "%s shell end 400s exit 0 [.] %s" % (stamp(700), land),
            "%s result {\"status\": \"landed\"}" % stamp(700),
        ])
        # The first build and a quarter of the landing account for 200 s of build time.
        times = {"build": 200, "test": 300, "oracle": 50, "other": 0, "llm": 0, "wait": 0}
        data = self.data()
        self.assertEqual([loop["name"] for loop in data["loops"]], [ITEM])
        for row in (data["loops"][0], data["total"]):
            self.assertEqual(row["times"], times)
            self.assertEqual(row["wall"], 700)
            self.assertEqual(row["by_role"], {})

        # A legacy runner was an agent, even when it spent its time running a command.
        write(os.path.join(self.projects, "runner.jsonl"), [
            {"type": "agent-setting", "agentSetting": "nashi-runner", "sessionId": "runner"},
            {"type": "user", "timestamp": stamp(250), "message": {"role": "user", "content": "ITEM: " + ITEM}},
            {"type": "assistant", "timestamp": stamp(260), "message": {"id": "run", "content": [
                {"type": "tool_use", "id": "cmd", "name": "Bash", "input": {"command": "make test"}}]}},
            {"type": "user", "timestamp": stamp(300), "message": {"role": "user", "content": [
                {"type": "tool_result", "tool_use_id": "cmd"}]}},
        ])
        data = self.data()
        self.assertEqual([loop["name"] for loop in data["loops"]], [ITEM])
        for row in (data["loops"][0], data["total"]):
            self.assertEqual(row["times"], dict(times, llm=10, test=340))
            self.assertEqual(row["wall"], 700)
            self.assertEqual(row["by_role"], {"nashi-runner": 50})

    def test_a_run_moved_to_the_history_is_still_counted_once(self):
        args = json.dumps({"id": ITEM, "kind": "fix", "goal": "g", "milestone": 4})
        write(os.path.join(self.state, "history/Foundation_Demo.17/log"), [
            "%s run fix %s" % (stamp(0), args),
            "%s shell start [.] make build" % stamp(0),
            "%s shell end 30s exit 0 [.] make build" % stamp(30),
        ])
        self.assertEqual(self.loop()["times"]["build"], 30)

    def test_claude_and_codex_sessions_and_the_flow_of_one_item_are_one_loop(self):
        write(os.path.join(self.codex, "rollout-a.jsonl"), rollout(self.module.ROOT, TASK))
        write(os.path.join(self.state, "runs/Foundation_Demo/log"), [
            "%s run fix %s" % (stamp(100), json.dumps({"id": ITEM})),
            "%s shell start [.] make build" % stamp(100),
            "%s shell end 20s exit 0 [.] make build" % stamp(120),
        ])
        write(os.path.join(self.projects, "s-review.jsonl"), [
            {"type": "agent-setting", "agentSetting": "nashi-reviewer", "sessionId": "s"},
            {"type": "user", "timestamp": stamp(130), "message": {"role": "user", "content": "Review the item's diff.\nITEM: %s" % ITEM}},
            {"type": "assistant", "timestamp": stamp(140), "message": {"id": "m1", "model": "claude-opus-5-5", "content": [],
                                                                         "usage": {"input_tokens": 10, "output_tokens": 5}}},
        ])
        write(os.path.join(self.projects, "s-console.jsonl"), [
            {"type": "agent-setting", "agentSetting": "nashi-console", "sessionId": "c"},
            {"type": "user", "timestamp": stamp(0), "message": {"role": "user", "content": "Start."}},
            {"type": "assistant", "timestamp": stamp(5), "message": {"id": "m0", "model": "claude-opus-5-5", "content": [], "usage": {"input_tokens": 1, "output_tokens": 1}}},
        ])
        data = self.data()
        self.assertEqual([l["name"] for l in data["loops"]], [ITEM])
        loop = data["loops"][0]
        for row in (loop, data["total"]):
            self.assertEqual(row["by_role"], {"nashi-implementer": 80, "nashi-reviewer": 10})
            self.assertEqual(row["times"]["build"], 60 + 20)  # implementer and flow
            self.assertEqual(row["times"]["llm"], 30)
            self.assertEqual(row["wall"], 140)
        self.assertEqual(sorted(loop["models"]), ["astra", "opus"])
        self.assertEqual(data["console"]["by_role"], {"console": 5})
        self.assertEqual(data["planner"]["by_role"], {})

    def test_top_level_claude_worker_without_an_item_counts_in_console(self):
        write(os.path.join(self.projects, "review.jsonl"), [
            {"type": "agent-setting", "agentSetting": "nashi-reviewer", "sessionId": "review"},
            {"type": "user", "timestamp": stamp(10), "message": {"role": "user", "content": "Review the diff."}},
            {"type": "assistant", "timestamp": stamp(17), "message": {"id": "m1", "model": "claude-opus-5-5",
                "content": [], "usage": {"input_tokens": 12, "output_tokens": 5}}},
        ])
        data = self.data()
        self.assertEqual(data["loops"], [])
        self.assertEqual(data["planner"]["by_role"], {})
        self.assertEqual(data["console"]["by_role"], {"nashi-reviewer": 7})
        model = data["console"]["models"]["opus"]
        self.assertEqual((model["requests"], model["input_tokens"], model["output_tokens"]), (1, 12, 5))

    def test_planner_and_console_count_separate_sessions_in_the_last_24_hours(self):
        def claude(name, role, start, end, task="Start."):
            path = os.path.join(self.projects, name)
            lines = []
            if "/subagents/" in name:
                write(path + ".meta.json", [{"agentType": role}])
            else:
                lines.append({"type": "agent-setting", "agentSetting": role, "sessionId": name})
            write(path + ".jsonl", lines + [
                {"type": "user", "timestamp": stamp(start), "message": {"role": "user", "content": task}},
                {"type": "assistant", "timestamp": stamp(end), "message": {"id": name, "model": "claude-opus-5-5",
                                                                          "content": [], "usage": {"input_tokens": 10}}},
            ])

        claude("plan", "nashi-planner", 10, 16)
        claude("console", "nashi-console", 5, 15)
        claude("console/subagents/agent-plan", "nashi-planner", 0, 13)
        claude("console/subagents/agent-run", "nashi-runner", 17, 21)
        now = self.module.epoch(stamp(10)) + 86400
        without_loops = self.data(now=now)
        self.assertEqual(without_loops["loops"], [])
        claude("review", "nashi-reviewer", 12, 22, "Review.\nITEM: " + ITEM)
        data = self.data(now=now)
        self.assertEqual([loop["name"] for loop in data["loops"]], [ITEM])
        self.assertEqual(data["planner"], without_loops["planner"])
        self.assertEqual(data["console"], without_loops["console"])
        self.assertEqual(
            set(data), {"version", "now", "total", "planner", "harness_monitor", "console", "loops", "machine"},
        )
        self.assertEqual(data["total"]["by_role"], {"nashi-reviewer": 10})
        planner, console = data["planner"], data["console"]
        self.assertEqual(planner["name"], "planner (started by the dispatcher)")
        self.assertEqual(console["name"], "console session")
        self.assertEqual(planner["by_role"], {"nashi-planner": 9})
        self.assertEqual(console["by_role"], {"console": 5, "nashi-runner": 4})
        for row in (planner, console):
            self.assertEqual(row["start"], self.module.epoch(stamp(10)))
            self.assertEqual(row["models"]["opus"]["requests"], 1)

    def test_planner_that_ended_before_the_window_has_an_empty_row(self):
        write(os.path.join(self.codex, "rollout-plan.jsonl"), rollout(self.module.ROOT, "# Your role (nashi-planner)"))
        for item, start in (("old", 100), ("recent", 200)):
            write(os.path.join(self.state, "runs", item, "log"), [
                "%s run fix %s" % (stamp(start), json.dumps({"id": item})),
            ])
        data = self.data(now=self.module.epoch(stamp(100)) + 86400)
        self.assertEqual([loop["name"] for loop in data["loops"]], ["recent", "old"])
        planner = data["planner"]
        self.assertEqual(planner["by_role"], {})
        self.assertEqual(planner["models"], {})
        self.assertEqual((planner["start"], planner["end"], planner["wall"]), (None, None, 0))

    def test_codex_planner_counts_with_or_without_an_item(self):
        for suffix in ("", "ITEM: " + ITEM):
            with self.subTest(suffix=suffix):
                task = "# Your role (nashi-planner)\n\nPlan.\n" + suffix
                write(os.path.join(self.codex, "rollout-plan.jsonl"), rollout(self.module.ROOT, task))
                data = self.data()
                self.assertEqual(data["loops"], [])
                self.assertEqual(data["console"]["by_role"], {})
                self.assertEqual(data["planner"]["by_role"], {"nashi-planner": 80})
                self.assertEqual(data["planner"]["models"]["astra"]["requests"], 2)


if __name__ == "__main__":
    unittest.main()
