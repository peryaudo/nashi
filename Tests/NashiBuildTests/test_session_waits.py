# SPDX-License-Identifier: Apache-2.0
"""How long a command of `nashi` waits for its session (docs/spec/NashiHost/SessionRequests.md)."""
import json
import os
import runpy
import signal
import socket
import subprocess
import tempfile
import threading
import time
import unittest
from pathlib import Path


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300


class SessionWaitTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-waits-")
        cls.addClassCleanup(scratch.cleanup)
        cls.scratch = Path(scratch.name)
        executable = cls.scratch / "provider"
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        compiled = subprocess.run(
            [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
             *flags["swiftc_flags"], str(HERE / "SessionProvider.swift"),
             *flags["link_flags"], "-o", str(executable)],
            capture_output=True, text=True, timeout=HANG_LIMIT)
        if compiled.returncode != 0:
            raise RuntimeError(compiled.stderr)
        subprocess.run([REPOSITORY / "nashi", "install", "provider", executable], cwd=cls.scratch,
                       check=True, capture_output=True, timeout=HANG_LIMIT)

    def launch(self, mode):
        """A session of the provider: its id, its directory and the app's process ID."""
        result = subprocess.run([REPOSITORY / "nashi", "run", "provider", "--arg", mode], cwd=self.scratch,
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(result.returncode, 0, result.stderr)
        session = result.stdout.strip()
        directory = self.scratch / ".nashi/sessions" / session
        pid = int((directory / "pid").read_text())
        self.addCleanup(self.stop, pid)
        return session, directory, pid

    def stop(self, pid):
        try:
            os.kill(pid, signal.SIGKILL)
        except ProcessLookupError:
            pass

    def start(self, *arguments):
        process = subprocess.Popen([REPOSITORY / "nashi", *arguments], cwd=self.scratch,
                                   stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        self.addCleanup(process.communicate)
        self.addCleanup(process.kill)
        return process

    def test_a_tree_a_tap_and_a_picture_wait_for_a_busy_app(self):
        image = self.scratch / "busy.png"
        commands = {"tree": ("tree",), "tap": ("tap", "0.5,0.5"), "screenshot": ("screenshot", "-o", str(image))}
        sessions = {name: self.launch("busy")[0] for name in commands}
        began = time.monotonic()
        running = {name: self.start(*arguments, "--session", sessions[name])
                   for name, arguments in commands.items()}
        results, waited = {}, {}

        def collect(name):
            results[name] = running[name].communicate(timeout=HANG_LIMIT)
            waited[name] = time.monotonic() - began

        threads = [threading.Thread(target=collect, args=(name,)) for name in commands]
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
        for name, process in running.items():
            with self.subTest(command=name):
                self.assertEqual(process.returncode, 0, results[name][1])
                self.assertGreaterEqual(waited[name], 40)
        self.assertEqual(results["tree"][0], '{"root":{"class":"FixedView","frame":[0,0,1,1]}}\n')
        self.assertEqual(results["screenshot"][0], f"{image}\n")
        self.assertTrue(image.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"))

    def test_an_app_that_is_killed_ends_the_command_that_waits(self):
        session, directory, pid = self.launch("hang")
        command = self.start("tree", "--session", session)
        deadline = time.monotonic() + HANG_LIMIT
        while not (held := [line for line in (directory / "output.log").read_text().splitlines(True)
                            if line.startswith("holding ") and line.endswith("\n")]):
            self.assertIsNone(command.poll())
            self.assertLess(time.monotonic(), deadline, "the app did not take the request")
            time.sleep(0.02)
        self.addCleanup(self.stop, int(held[0].split()[1]))
        began = time.monotonic()
        os.kill(pid, signal.SIGKILL)
        output, errors = command.communicate(timeout=HANG_LIMIT)
        self.assertLess(time.monotonic() - began, 5)
        self.assertEqual((command.returncode, output, errors),
                         (1, "", "nashi: invalid session response header\n"))

    def test_an_answer_that_never_comes_names_the_request_and_the_time(self):
        # The script's own limit is too long to wait for here.
        script = runpy.run_path(str(REPOSITORY / "nashi"), run_name="nashi_script")
        self.assertEqual(script["ANSWER_LIMIT"], 600)
        request = script["session_request"]
        request.__globals__["ANSWER_LIMIT"] = 0.2
        with tempfile.TemporaryDirectory(prefix="nashi-silent-") as scratch:
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as server:
                server.bind(str(Path(scratch) / "requests.sock"))
                server.listen()
                with self.assertRaises(TimeoutError) as raised:
                    request(Path(scratch), 2, "screenshot")
        self.assertEqual(str(raised.exception), "the app did not answer the screenshot request within 0.2 seconds")


if __name__ == "__main__":
    unittest.main()
