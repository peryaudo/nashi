#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of `tools/r2 exists` and of what harness/oracle-daemon does with its status, run by `make check`.

tools/r2 talks to a local HTTP server that answers HEAD with a chosen status, or to a port that
answers nothing. `exists` must end with 0 only for HTTP 200, 1 only for HTTP 404, 3 with a
diagnostic for any other answer, and 4 with a diagnostic when no answer came. The daemon's cache
check runs the real tools/r2 against the same server: only status 1 lets the probe run again on
the Mac; 3 and 4 keep the cached outcome and give the probe a screenshot_error.
"""
import http.server
import importlib.machinery
import importlib.util
import os
import socket
import subprocess
import tempfile
import threading
import unittest
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
R2 = os.path.join(ROOT, "tools", "r2")
# The local servers are reached directly whatever proxy the environment names.
NO_PROXY = {"no_proxy": "*", "NO_PROXY": "*"}
KEY = "shots/mac/env/Foundation/Data/count/digest/main.png"


class Server:
    """Answers every HEAD with self.status; counts the requests and any PUT."""

    def __init__(self):
        outer = self
        self.status, self.heads, self.puts = 200, 0, 0

        class Handler(http.server.BaseHTTPRequestHandler):
            def do_HEAD(self):
                outer.heads += 1
                self.send_response(outer.status)
                self.send_header("Content-Length", "0")
                self.end_headers()

            def do_GET(self):
                self.send_response(500)
                self.send_header("Content-Length", "0")
                self.end_headers()

            def do_PUT(self):
                outer.puts += 1
                self.send_response(500)
                self.send_header("Content-Length", "0")
                self.end_headers()

            def log_message(self, *args):
                pass

        self.httpd = http.server.HTTPServer(("127.0.0.1", 0), Handler)
        self.thread = threading.Thread(target=self.httpd.serve_forever, daemon=True)
        self.thread.start()
        self.endpoint = "http://127.0.0.1:%d" % self.httpd.server_address[1]

    def close(self):
        self.httpd.shutdown()
        self.httpd.server_close()


class Silent:
    """A listening port that closes every connection without an answer."""

    def __init__(self):
        self.sock = socket.socket()
        self.sock.bind(("127.0.0.1", 0))
        self.sock.listen(8)
        self.running = True
        self.thread = threading.Thread(target=self.serve, daemon=True)
        self.thread.start()
        self.endpoint = "http://127.0.0.1:%d" % self.sock.getsockname()[1]

    def serve(self):
        while self.running:
            try:
                connection, _ = self.sock.accept()
            except OSError:
                return
            connection.recv(65536)
            connection.close()

    def close(self):
        self.running = False
        self.sock.close()


def closed_endpoint():
    sock = socket.socket()
    sock.bind(("127.0.0.1", 0))
    port = sock.getsockname()[1]
    sock.close()
    return "http://127.0.0.1:%d" % port


def credentials(endpoint):
    return {"R2_BUCKET": "bucket", "R2_ENDPOINT": endpoint, "R2_ACCESS_KEY_ID": "id", "R2_SECRET_ACCESS_KEY": "secret"}


def set_environment(values):
    """Sets the R2_ variables for this process (the daemon's tools/r2 inherits them) and returns
    a function that restores them."""
    names = ("R2_BUCKET", "R2_ENDPOINT", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY", "no_proxy", "NO_PROXY")
    saved = {name: os.environ.get(name) for name in names}
    for name in names:
        os.environ.pop(name, None)
    os.environ.update(values)
    os.environ.update(NO_PROXY)

    def restore():
        for name, value in saved.items():
            if value is None:
                os.environ.pop(name, None)
            else:
                os.environ[name] = value
    return restore


def run_exists(values, key=KEY):
    environment = {name: value for name, value in os.environ.items() if not name.startswith("R2_")}
    environment.update(values)
    environment.update(NO_PROXY)
    done = subprocess.run([R2, "exists", key], env=environment, stdin=subprocess.DEVNULL,
                          capture_output=True, text=True, timeout=HANG_LIMIT)
    return done.returncode, done.stdout + done.stderr


class ExistsTests(unittest.TestCase):
    def setUp(self):
        self.server = Server()
        self.addCleanup(self.server.close)

    def test_200_is_0_without_output(self):
        self.server.status = 200
        self.assertEqual(run_exists(credentials(self.server.endpoint)), (0, ""))
        self.assertEqual(self.server.heads, 1)

    def test_404_is_1_without_output(self):
        self.server.status = 404
        self.assertEqual(run_exists(credentials(self.server.endpoint)), (1, ""))
        self.assertEqual(self.server.heads, 1)

    def test_every_other_answer_is_3_with_its_status(self):
        for status in (201, 204, 400, 401, 403, 409, 429, 500, 503):
            with self.subTest(status=status):
                self.server.status = status
                code, output = run_exists(credentials(self.server.endpoint))
                self.assertEqual(code, 3, output)
                self.assertIn("r2: exists got HTTP %d for %s" % (status, KEY), output)
        self.assertEqual(self.server.heads, 9)

    def test_refused_connection_is_4_with_a_diagnostic(self):
        code, output = run_exists(credentials(closed_endpoint()))
        self.assertEqual(code, 4, output)
        self.assertTrue(output.startswith("r2: exists could not ask the bucket: HEAD /bucket/"), output)
        self.assertNotIn("Traceback", output)

    def test_closed_without_answer_is_4_with_a_diagnostic(self):
        silent = Silent()
        self.addCleanup(silent.close)
        code, output = run_exists(credentials(silent.endpoint))
        self.assertEqual(code, 4, output)
        self.assertTrue(output.startswith("r2: exists could not ask the bucket: HEAD /bucket/"), output)
        self.assertNotIn("Traceback", output)

    def test_malformed_endpoint_is_4_with_a_diagnostic(self):
        for endpoint in ("http://[::1", "://host"):
            with self.subTest(endpoint=endpoint):
                code, output = run_exists(credentials(endpoint))
                self.assertEqual(code, 4, output)
                self.assertTrue(output.startswith("r2: exists could not ask the bucket: HEAD "), output)
                self.assertNotIn("Traceback", output)

    def test_key_that_is_not_utf8_is_4_with_a_diagnostic(self):
        code, output = run_exists(credentials(self.server.endpoint), key=os.fsdecode(b"shots/\xff.png"))
        self.assertEqual(code, 4, output)
        self.assertTrue(output.startswith("r2: exists could not ask the bucket: HEAD "), output)
        self.assertNotIn("Traceback", output)
        self.assertEqual(self.server.heads, 0)

    def test_each_missing_credential_is_4_and_named(self):
        for name in ("R2_BUCKET", "R2_ENDPOINT", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"):
            for value in (None, ""):
                with self.subTest(name=name, value=value):
                    values = credentials(self.server.endpoint)
                    if value is None:
                        del values[name]
                    else:
                        values[name] = value
                    code, output = run_exists(values)
                    self.assertEqual(code, 4, output)
                    self.assertEqual(output, "r2: exists could not ask the bucket: %s not set\n" % name)
        self.assertEqual(self.server.heads, 0)


def load_daemon():
    loader = importlib.machinery.SourceFileLoader("nashi_oracle_daemon", os.path.join(HARNESS, "oracle-daemon"))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class DaemonTests(unittest.TestCase):
    """cache_load and upload of harness/oracle-daemon, with the cache in a scratch directory."""

    ENV = "e" * 64

    def setUp(self):
        self.daemon = load_daemon()
        self.run_module = self.daemon.run_module()
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.scratch = scratch.name
        self.daemon.CACHE_PUBLIC = os.path.join(self.scratch, "cache", "results")
        self.daemon.CACHE_HOLDOUT = os.path.join(self.scratch, "cache", "holdout")
        self.server = Server()
        self.addCleanup(self.server.close)
        self.addCleanup(set_environment(credentials(self.server.endpoint)))
        cached = self.daemon.Probe("Foundation/Data/count", False, "d" * 64)
        cached.status, cached.detail, cached.screenshots = "quarantined", "the run disagreed", [KEY]
        self.daemon.cache_store(cached, self.ENV)

    def load(self):
        probe = self.daemon.Probe("Foundation/Data/count", False, "d" * 64)
        return probe, self.daemon.cache_load(self.run_module, probe, self.ENV)

    def test_present_screenshot_uses_the_entry(self):
        self.server.status = 200
        probe, settled = self.load()
        self.assertTrue(settled)
        self.assertEqual((probe.status, probe.cached, probe.screenshots, probe.screenshot_error), ("quarantined", True, [KEY], None))

    def test_404_runs_the_probe_again(self):
        self.server.status = 404
        probe, settled = self.load()
        self.assertFalse(settled)
        self.assertEqual((probe.status, probe.cached), (None, False))

    def test_other_answer_is_a_screenshot_error_and_no_run(self):
        for status in (403, 500):
            with self.subTest(status=status):
                self.server.status = status
                probe, settled = self.load()
                self.assertTrue(settled)
                self.assertEqual((probe.status, probe.cached, probe.screenshots), ("quarantined", True, []))
                self.assertIn("(status 3)", probe.screenshot_error)
                self.assertIn("r2: exists got HTTP %d for %s" % (status, KEY), probe.screenshot_error)
                self.assertEqual(probe.entry()["screenshot_error"], probe.screenshot_error)

    def test_no_answer_is_a_screenshot_error_and_no_run(self):
        os.environ["R2_ENDPOINT"] = closed_endpoint()
        probe, settled = self.load()
        self.assertTrue(settled)
        self.assertEqual((probe.status, probe.cached, probe.screenshots), ("quarantined", True, []))
        self.assertIn("(status 4)", probe.screenshot_error)
        self.assertIn("r2: exists could not ask the bucket", probe.screenshot_error)

    def test_upload_puts_nothing_when_exists_cannot_say(self):
        self.server.status = 403
        with self.assertRaises(ValueError) as raised:
            self.daemon.upload(b"png", KEY, self.scratch)
        self.assertIn("(status 3)", str(raised.exception))
        self.assertEqual((self.server.heads, self.server.puts), (1, 0))
        self.assertFalse(os.path.lexists(os.path.join(self.scratch, "shot.png")))


if __name__ == "__main__":
    unittest.main()
