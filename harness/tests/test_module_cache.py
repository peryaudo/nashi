# SPDX-License-Identifier: Apache-2.0
"""Both compilers keep implicit Clang modules in the checkout that built them."""
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
from checkout_env import checkout_env


class ModuleCacheTests(unittest.TestCase):
    def run_command(self, args, cwd, env):
        result = subprocess.run(args, cwd=cwd, env=env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(result.returncode, 0, f"{args}\n{result.stdout}{result.stderr}")
        return result.stdout.strip()

    def test_checkout_defaults_and_explicit_overrides(self):
        with tempfile.TemporaryDirectory(prefix="nashi-module-cache-") as directory:
            scratch = Path(directory)
            shared = scratch / "cache" / "clang" / "ModuleCache"
            shared.mkdir(parents=True)
            inherited = dict(os.environ, CLANG_MODULE_CACHE_PATH=str(shared),
                             XDG_CACHE_HOME=str(shared.parents[1]))
            official = Path(self.run_command(
                ["bash", "-ec", '. harness/env.sh && printf "%s" "$NASHI_TOOLCHAIN"'],
                ROOT, os.environ))
            build = runpy.run_path(str(ROOT / "toolchain/build"))
            kept_build = os.path.join(build["toolchain_dir"](), "build")
            kept, triple = build["good_stdlib"](kept_build)
            toolchains = (
                (official / "usr/bin/swiftc", official / "usr/bin/clang", []),
                (Path(kept), Path(build["good_clang"](kept_build)), ["-target", triple]),
            )
            checkouts = [scratch / "checkout one", scratch / "checkout two"]
            for checkout in checkouts:
                (checkout / "harness").mkdir(parents=True)
                (checkout / "toolchain").mkdir()
                for name in ("harness/env.sh", "harness/checkout_env.py", "toolchain/SWIFT_VERSION"):
                    shutil.copyfile(ROOT / name, checkout / name)
                self.run_command(["git", "init", "-q"], checkout, inherited)
                for module in ("CacheSwift", "CacheClang"):
                    (checkout / f"{module}.h").write_text("enum { sample = 1 };\n")
                (checkout / "module.modulemap").write_text(
                    'module CacheSwift { header "CacheSwift.h" export * }\n'
                    'module CacheClang { header "CacheClang.h" export * }\n')
                (checkout / "sample.swift").write_text("import CacheSwift\nlet value = sample\n")
                (checkout / "sample.m").write_text("@import CacheClang;\nint value = sample;\n")

            for swiftc, clang, target in toolchains:
                for index, checkout in enumerate(checkouts):
                    with self.subTest(compiler=swiftc, checkout=checkout):
                        compiler_name = "kept" if target else "official"
                        build_dir = checkout / ".build"
                        resources = build_dir / compiler_name / "swift"
                        resources.mkdir(parents=True)
                        for entry in (swiftc.parent.parent / "lib/swift").iterdir():
                            (resources / entry.name).symlink_to(entry)

                        # Exercise the flow's environment and env.sh's shell entry point.
                        if index == 0:
                            prefix = []
                            env = checkout_env(checkout, inherited)
                        else:
                            prefix = ["bash", "-ec", '. harness/env.sh && exec "$@"', "compiler"]
                            env = inherited

                        swift = [swiftc, *target, "-resource-dir", resources, "-I", ".", "-typecheck", "sample.swift"]
                        c = [clang, *target, "-fmodules", "-I", ".", "-fsyntax-only", "sample.m"]
                        default = build_dir / "clang-module-cache"
                        before = set(scratch.rglob("*.pcm"))
                        before_local = set(default.rglob("*.pcm"))
                        self.run_command(prefix + swift, checkout, env)
                        self.run_command(prefix + c, checkout, env)
                        added = set(scratch.rglob("*.pcm")) - before
                        self.assertEqual(added, set(default.rglob("*.pcm")) - before_local)
                        for module in ("CacheSwift", "CacheClang"):
                            self.assertTrue(any(path.name.startswith(module + "-") for path in added), added)
                        explicit = build_dir / compiler_name / "explicit"
                        self.run_command(prefix + swift + ["-module-cache-path", explicit], checkout, env)
                        self.run_command(prefix + c + [f"-fmodules-cache-path={explicit}"], checkout, env)
                        for module in ("CacheSwift", "CacheClang"):
                            self.assertTrue(list(explicit.rglob(f"{module}-*.pcm")))
                        self.assertEqual(set(scratch.rglob("*.pcm")) - before - added, set(explicit.rglob("*.pcm")))
                        self.assertEqual(set(default.rglob("*.pcm")), before_local | added)
                        self.assertEqual(list(shared.iterdir()), [])


if __name__ == "__main__":
    unittest.main()
