# SPDX-License-Identifier: Apache-2.0
"""Tests of the frontend job tools/build --typecheck-job takes from the compiler's driver."""
import importlib.machinery
import importlib.util
import os
import subprocess
import unittest
import unittest.mock

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FLAGS = {"version": 1, "triple": "t", "swiftc": "/sc", "clang": "/cl", "swiftc_flags": ["-I", "/include"], "clang_flags": [], "link_flags": []}


def load_build():
    loader = importlib.machinery.SourceFileLoader("nashi_tools_build", os.path.join(ROOT, "tools", "build"))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module


class TypecheckJob(unittest.TestCase):
    def setUp(self):
        self.build = load_build()

    def job(self, printed, status=0, staged=True, build="target"):
        answer = subprocess.CompletedProcess([], status, printed, "the driver's words")
        with unittest.mock.patch.object(self.build.os.path, "lexists", return_value=staged), \
                unittest.mock.patch.object(self.build, "read_flags", return_value=FLAGS), \
                unittest.mock.patch.object(self.build, "swift_sources", return_value=["/stage/a.swift"]), \
                unittest.mock.patch.object(self.build, "ENV", {"SWIFT_EXEC": "/toolchain/swiftc"}), \
                unittest.mock.patch.object(self.build, "ask", return_value=b"/build/debug\n") as ask, \
                unittest.mock.patch.object(self.build.subprocess, "run", return_value=answer) as run:
            made = self.build.typecheck_job("/stage", build)
        if staged:
            command = run.call_args[0][0]
            self.assertIn("-driver-print-jobs", command)
            self.assertIn("-show-diagnostics-after-fatal", command)
            self.assertNotIn("-whole-module-optimization", command)
            if build == "toolchain":
                ask.assert_called_once_with(["swift", "build", "--show-bin-path"])
                self.assertEqual(command[:12], [
                    "/toolchain/swiftc", "-swift-version", "6", "-module-name", "ProbeStage", "-parse-as-library",
                    "-Onone", "-D", "SWIFT_PACKAGE", "-D", "DEBUG", "-I",
                ])
                self.assertEqual(command[12], "/build/debug")
        return made

    def test_the_job_of_a_frontend_with_a_primary_file_is_the_answer(self):
        self.assertEqual(self.job("/clang x\n/fe -frontend -c -primary-file /stage/a.swift -o a.o\n"),
                         ["/fe", "-frontend", "-c", "-primary-file", "/stage/a.swift", "-o", "a.o"])

    def test_a_response_file_is_replaced_by_the_arguments_printed_after_it(self):
        self.assertEqual(self.job("/fe @/tmp/arguments-1.resp # -frontend -c -primary-file /stage/a.swift\n"),
                         ["/fe", "-frontend", "-c", "-primary-file", "/stage/a.swift"])

    def test_no_stage_gives_no_job(self):
        self.assertIsNone(self.job("", staged=False))

    def test_toolchain_job_reads_modules_of_the_worktree(self):
        job = ["/fe", "-frontend", "-c", "-primary-file", "/stage/a.swift"]
        self.assertEqual(self.job(" ".join(job), build="toolchain"), job)

    def test_a_driver_that_fails_or_prints_no_job_fails(self):
        for printed, status in (("", 0), ("/fe -frontend -emit-module /stage/a.swift\n", 0), ("/fe -frontend -c -primary-file /stage/a.swift\n", 1)):
            with self.subTest(printed=printed, status=status), self.assertRaises(self.build.Failed):
                self.job(printed, status)


if __name__ == "__main__":
    unittest.main()
