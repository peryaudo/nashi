# SPDX-License-Identifier: Apache-2.0
"""`nashi run --network live` against servers of this test's own on the loopback address."""
import base64
import gzip
import http.server
import json
import os
import socket
import ssl
import subprocess
import tempfile
import threading
import time
import unittest
from pathlib import Path


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    def reply(self, status, body, headers=(), length=None):
        self.send_response(status)
        for name, value in headers:
            self.send_header(name, value)
        self.send_header("Content-Length", str(len(body) if length is None else length))
        self.send_header("Connection", "close")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)
            self.wfile.flush()
        self.close_connection = True

    def wait_for_close(self):
        # Ends when the client goes away, or after a bound no passing test reaches.
        self.connection.settimeout(60)
        try:
            while self.connection.recv(4096):
                pass
        except OSError:
            pass

    def send_pieces(self, count, pause):
        try:
            for _ in range(count):
                time.sleep(pause)
                self.wfile.write(b"a")
                self.wfile.flush()
        except OSError:
            pass

    def handle_request(self):
        body = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        path = self.path.split("?")[0]
        port = self.server.server_address[1]
        self.close_connection = True
        if path == "/echo":
            headers = {name.lower(): value for name, value in self.headers.items()}
            document = json.dumps({"method": self.command, "path": self.path, "headers": headers,
                                   "body": body.decode("latin-1")}).encode()
            self.reply(200, document, [("Content-Type", "application/json"), ("X-Twice", "one"),
                                       ("X-Twice", "two")])
        elif path == "/length":
            self.reply(200, f"{len(body)} {sum(body)}".encode())
        elif path.startswith("/bytes/"):
            self.reply(200, bytes(int(path.rsplit("/", 1)[1])), [("Content-Type", "application/octet-stream")])
        elif path == "/gzip":
            self.reply(200, gzip.compress(("squeezed " * 200).encode()), [("Content-Encoding", "gzip")])
        elif path.startswith("/status/"):
            status = int(path.rsplit("/", 1)[1])
            self.reply(status, f"status {status}".encode(), [("WWW-Authenticate", "Bearer")])
        elif path == "/redirect/away":
            self.reply(302, b"", [("Location", f"http://localhost:{port}/echo")])
        elif path == "/redirect/far":
            self.reply(302, b"", [("Location", f"http://localhost:{port}/redirect/302")])
        elif path.startswith("/redirect/"):
            self.reply(int(path.rsplit("/", 1)[1]), b"moved", [("Location", "/echo")])
        elif path == "/loop":
            self.reply(302, b"", [("Location", "/loop")])
        elif path == "/cookies":
            self.reply(200, b"", [("Set-Cookie", "first=1; Path=/; Expires=Wed, 01 Jan 2070 00:00:00 GMT"),
                                  ("Set-Cookie", "second=2; Path=/")])
        elif path == "/drop":
            pass
        elif path == "/half":
            self.reply(200, b"half", length=100)
        elif path == "/half-wait":
            self.reply(200, b"x" * 1000, [("Content-Type", "application/json")], length=2000)
            self.wait_for_close()
        elif path == "/garbage":
            self.wfile.write(b"not an HTTP response\r\n\r\n")
        elif path == "/stall":
            self.wait_for_close()
        elif path == "/dribble":
            self.reply(200, b"", [("Content-Type", "application/json")], length=40)
            self.send_pieces(40, 0.1)
        elif path == "/endless":
            # More than it sends before it gives up, so the load never ends by itself.
            self.reply(200, b"", [("Content-Type", "application/json")], length=10**6)
            self.send_pieces(1200, 0.05)
        elif path == "/gate":
            self.reply(200, b"x" * 1000, [("Content-Type", "application/json")], length=2000)
            if self.server.gate.wait(60):
                self.wfile.write(b"x" * 1000)
                self.wfile.flush()
        elif path == "/held":
            time.sleep(1)
            self.reply(200, b"held")
        else:
            self.reply(500, b"unknown path")

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = do_HEAD = handle_request


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def __init__(self, *args):
        super().__init__(*args)
        self.gate = threading.Event()

    def handle_error(self, request, client_address):
        pass  # A client that gives up on a certificate or a load is what several tests do.


class NetworkLiveTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.scratch_directory = tempfile.TemporaryDirectory(prefix="nashi-live-")
        cls.scratch = Path(cls.scratch_directory.name)
        cls.servers = []
        cls.environment = {name: value for name, value in os.environ.items()
                           if not name.lower().endswith("_proxy") and name != "NASHI_NETWORK_CA_FILE"}
        cls.executable = executable = cls.scratch / "network-live"
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        compiled = subprocess.run(
            [flags["swiftc"], "-target", flags["triple"], "-swift-version", "5",
             *flags["swiftc_flags"], str(HERE / "NetworkLiveApp.swift"), *flags["link_flags"],
             "-o", str(executable)],
            capture_output=True, text=True, timeout=HANG_LIMIT)
        if compiled.returncode != 0:
            raise AssertionError(compiled.stderr)
        cls.command("install", "network-live", str(executable))

    @classmethod
    def tearDownClass(cls):
        for server in cls.servers:
            server.shutdown()
            server.server_close()
        cls.scratch_directory.cleanup()

    @classmethod
    def command(cls, *args, status=0, environment=None):
        result = subprocess.run([REPOSITORY / "nashi", *args], cwd=cls.scratch, capture_output=True,
                                text=True, timeout=HANG_LIMIT, env=environment or cls.environment)
        if result.returncode != status:
            sessions = cls.scratch / ".nashi/sessions/latest/output.log"
            log = sessions.read_text(errors="replace")[-4000:] if sessions.is_file() else ""
            raise AssertionError(f"nashi {args} exited {result.returncode}: {result.stderr}\n{log}")
        return result

    @classmethod
    def serve(cls, context=None):
        server = Server(("127.0.0.1", 0), Handler)
        if context is not None:
            server.socket = context.wrap_socket(server.socket, server_side=True)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        cls.servers.append(server)
        return f"{'http' if context is None else 'https'}://127.0.0.1:{server.server_address[1]}"

    def run_app(self, mode, *args, options=("--network", "live"), environment=None):
        arguments = [item for argument in (mode, *args) for item in ("--arg", argument)]
        session = self.command("run", "network-live", *options, *arguments, "--wait",
                               environment=environment).stdout.strip()
        log = (self.scratch / ".nashi/sessions" / session / "output.log").read_text()
        self.assertEqual(log.splitlines()[-1:], [f"{mode} verified"], log)

    def test_without_the_option_no_request_leaves(self):
        address = self.serve()
        self.run_app("stub", address, options=())
        self.run_app("stub", address, options=("--network", "stub"))
        self.command("run", "network-live", "--network", "other", status=2)

    def test_requests_and_responses(self):
        self.run_app("requests", self.serve())

    def test_a_timeout_of_zero_traps(self):
        arguments = ("--arg", "zero-timeout", "--arg", self.serve())
        result = self.command("run", "network-live", "--network", "live", *arguments, "--wait", status=4)
        session = result.stdout.strip()
        log = (self.scratch / ".nashi/sessions" / session / "output.log").read_text()
        self.assertIn("URLRequest.timeoutInterval", log)

    def test_delegate_order(self):
        self.run_app("delegates", self.serve())

    def test_redirects(self):
        self.run_app("redirects", self.serve())

    def test_cookies(self):
        self.run_app("cookies", self.serve())

    def test_failures_timeouts_and_cancellation(self):
        with socket.socket() as unused:
            unused.bind(("127.0.0.1", 0))
            self.run_app("failures", self.serve(), str(unused.getsockname()[1]))

    def test_limits_without_a_session(self):
        environment = {name: value for name, value in self.environment.items() if name != "NASHI_CLOCK"}
        result = subprocess.run([self.executable, "limits", self.serve()], capture_output=True, text=True,
                                timeout=HANG_LIMIT, env=dict(environment, NASHI_NETWORK="live"))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines()[-1:], ["limits verified"], result.stdout)

    def start_app(self, mode):
        """A session of the app left running, and a wait for a line of its log."""
        address = self.serve()
        session = self.command("run", "network-live", "--network", "live", "--arg", mode,
                               "--arg", address).stdout.strip()
        log = self.scratch / ".nashi/sessions" / session / "output.log"

        def await_line(line):
            deadline = time.monotonic() + 60
            while line not in log.read_text().splitlines():
                self.assertLess(time.monotonic(), deadline, log.read_text())
                time.sleep(0.02)

        return session, await_line

    def test_a_clock_advance_ends_no_load(self):
        session, await_line = self.start_app("advance")
        gate = self.servers[-1].gate
        await_line("loading")
        self.command("clock", "advance", "3600", "--session", session)
        gate.set()
        await_line("advance verified")

    def test_fixtures_come_first(self):
        address = self.serve()
        scenario = self.scratch / "scenario"
        (scenario / "fixtures").mkdir(parents=True, exist_ok=True)
        (scenario / "fixtures/body").write_text("fixture")
        (scenario / "scenario.json").write_text(json.dumps({"version": 1, "steps": [], "fixtures": [
            {"method": "GET", "url": address + "/injected", "file": "body", "contentType": "text/plain",
             "status": 201}]}))
        self.run_app("fixtures", address, options=("--network", "live", "--fixtures", str(scenario)))

    def test_a_background_session_sends_nothing(self):
        address = self.serve()
        scenario = self.scratch / "background"
        (scenario / "fixtures").mkdir(parents=True, exist_ok=True)
        (scenario / "fixtures/body").write_text("fixture")
        (scenario / "scenario.json").write_text(json.dumps({"version": 1, "steps": [], "fixtures": [
            {"method": "GET", "url": address + "/injected", "file": "body", "contentType": "text/plain"}]}))
        result = self.command("run", "network-live", "--network", "live", "--fixtures", str(scenario),
                              "--arg", "background", "--arg", address, "--wait", status=4)
        log = (self.scratch / ".nashi/sessions" / result.stdout.strip() / "output.log").read_text()
        self.assertEqual(log.splitlines()[:1], ["injected"], log)
        self.assertIn("URLSessionTask.resume()", log)

    def test_connectivity(self):
        session, await_line = self.start_app("connectivity")
        await_line("loading")
        self.command("network", "offline", "--session", session)
        await_line("waiting")
        self.command("network", "online", "--session", session)
        await_line("connectivity verified")

    def test_certificates(self):
        keys = self.scratch / "certificates"
        keys.mkdir(exist_ok=True)

        def openssl(*args):
            subprocess.run(["openssl", *args], cwd=keys, check=True, capture_output=True, timeout=HANG_LIMIT)

        def signed(name, issuer=None, names="IP:127.0.0.1", dates=("20200101000000Z", "20700101000000Z")):
            (keys / f"{name}.ext").write_text(
                f"subjectAltName={names}\nbasicConstraints=CA:{'TRUE' if name.startswith('root') else 'FALSE'}\n")
            (keys / f"{name}.cnf").write_text(
                "[ca]\ndefault_ca=test\n[test]\ndatabase=index.txt\nnew_certs_dir=.\nrand_serial=yes\n"
                "default_md=sha256\npolicy=any\nunique_subject=no\n[any]\ncommonName=supplied\n")
            (keys / "index.txt").touch()
            openssl("req", "-newkey", "rsa:2048", "-nodes", "-subj", f"/CN={name}", "-keyout", f"{name}.key",
                    "-out", f"{name}.csr")
            signer = (["-selfsign", "-keyfile", f"{name}.key"] if issuer is None
                      else ["-cert", f"{issuer}.pem", "-keyfile", f"{issuer}.key"])
            openssl("ca", "-batch", "-notext", "-config", f"{name}.cnf", *signer, "-in", f"{name}.csr",
                    "-extfile", f"{name}.ext", "-startdate", dates[0], "-enddate", dates[1], "-out", f"{name}.pem")

        def serve(name, *chain):
            context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
            pem = keys / f"{name}.chain.pem"
            pem.write_text("".join((keys / f"{part}.pem").read_text() for part in (name, *chain)))
            context.load_cert_chain(pem, keys / f"{name}.key")
            return self.serve(context)

        signed("trusted")
        signed("expired", dates=("20200101000000Z", "20210101000000Z"))
        signed("early", dates=("20690101000000Z", "20700101000000Z"))
        signed("elsewhere", names="DNS:elsewhere.invalid")
        signed("self")
        signed("root")
        signed("leaf", issuer="root")
        bundle = keys / "bundle.pem"
        bundle.write_text("".join((keys / f"{name}.pem").read_text()
                                  for name in ("trusted", "expired", "early", "elsewhere")))
        refused = {serve("self"): -1202, serve("elsewhere"): -1202, serve("expired"): -1201,
                   serve("early"): -1204, serve("leaf", "root"): -1203,
                   self.serve().replace("http://", "https://"): -1200}
        self.run_app("tls", serve("trusted"), *[str(item) for pair in refused.items() for item in pair],
                     environment=dict(self.environment, NASHI_NETWORK_CA_FILE=str(bundle)))


if __name__ == "__main__":
    unittest.main()
