# SPDX-License-Identifier: Apache-2.0
"""The AAC build and loader can be tested without a host installation of FFmpeg."""
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
import aac_library
from hang_limit import HANG_LIMIT


def framework_builder():
    path = ROOT / "Sources/ObjCRuntime/build-frameworks"
    loader = importlib.machinery.SourceFileLoader("build_frameworks_for_aac_test", str(path))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class OptionalAAC(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)
        self.home = self.root / "home"
        self.home.mkdir()
        self.prefix = self.root / "ffmpeg"
        self.pc = self.prefix / "lib/pkgconfig"
        self.pc.mkdir(parents=True)
        empty = self.root / "empty"
        empty.mkdir()
        self.env = dict(os.environ, HOME=str(self.home), PKG_CONFIG_LIBDIR=str(empty), PKG_CONFIG_PATH="")
        self.env.pop("LD_LIBRARY_PATH", None)
        self.env.pop("LD_PRELOAD", None)
        self.clang = shutil.which("clang")
        self.assertIsNotNone(self.clang)
        self.setting = self.home / ".nashi.env"

    def command(self, *args, env=None):
        return subprocess.run(args, cwd=ROOT, env=self.env if env is None else env, check=True,
                              capture_output=True, text=True, timeout=HANG_LIMIT).stdout.strip()

    def install(self):
        headers = {"libavutil": "avutil.h", "libavcodec": "avcodec.h",
                   "libavformat": "avformat.h", "libswresample": "swresample.h"}
        for package in aac_library.PACKAGES:
            header = self.prefix / "include" / package / headers[package]
            header.parent.mkdir(parents=True)
            header.write_text(f"const char *{package[3:]}_license(void);\n")
            (self.pc / f"{package}.pc").write_text(
                f"prefix={self.prefix}\nName: {package}\nDescription: license stand-in\nVersion: 1\n"
                f"Libs: -L\x24{{prefix}}/lib -l{package[3:]}\nCflags: -I\x24{{prefix}}/include\n")
            license_text = aac_library.LICENSES[1 if package == "libavutil" else 0]
            self.shared_library(self.prefix / "lib", package, license_text)

    def shared_library(self, directory, package, license_text):
        source = self.root / "license.c"
        source.write_text(f'const char *{package[3:]}_license(void) {{ return "{license_text}"; }}\n')
        soname = f"{package}.so"
        self.command(self.clang, "-shared", "-fPIC", f"-Wl,-soname,{soname}", source, "-o", directory / soname)

    def build_audio(self, name, decoder):
        output = self.root / name
        include, lib = output / "include", output / "lib"
        include.mkdir(parents=True)
        lib.mkdir()
        audio = ROOT / "Sources/ObjCRuntime/AudioBackend"
        flags = ["-isystem", str(ROOT / "ThirdParty/miniaudio"), "-lm", "-lpthread", "-ldl", *decoder.flags]
        if decoder.flags:
            flags.append(str(audio / "aac.c"))
        framework_builder().build_interface_library(
            self.clang, self.command(self.clang, "-dumpmachine"), str(include), str(lib), str(audio),
            "CNashiAudio", "NashiAudio", flags, HANG_LIMIT, autolink=True)
        return lib / "libNashiAudio.so"

    def available(self, library, *, env=None):
        return self.command(sys.executable, "-B", "-c",
                            "import ctypes, sys; print(ctypes.CDLL(sys.argv[1]).nashi_audio_has_aac())",
                            library, env=env)

    def test_link_and_runtime_gate(self):
        # An inherited prefix alone is ignored, even when it points to an installed decoder.
        self.install()
        self.env["NASHI_AAC_LIBRARY_PREFIX"] = str(self.prefix)
        absent = aac_library.discover(self.env)
        self.assertEqual(absent.flags, [])
        lib = self.build_audio("absent", absent)
        self.assertEqual(self.available(lib), "0")
        self.assertNotIn("libav", self.command("readelf", "-d", lib))

        self.setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{self.prefix}"\n')
        allowed = aac_library.discover(self.env)
        self.assertTrue(allowed.flags)
        self.assertEqual(allowed.rejection, "")
        lib = self.build_audio("allowed", allowed)
        dynamic = self.command("readelf", "-d", lib)
        for package in aac_library.PACKAGES:
            self.assertIn(f"[{package}.so]", dynamic)
        self.assertIn(f"[{self.prefix / 'lib'}]", dynamic)
        self.assertEqual(self.available(lib), "1")

        override = self.root / "override"
        override.mkdir()
        for package in aac_library.PACKAGES:
            with self.subTest(package=package):
                self.shared_library(override, package, "GPL version 2 or later")
                override_env = dict(self.env, LD_LIBRARY_PATH=str(override))
                self.assertEqual(self.available(lib, env=override_env), "0")
                (override / f"{package}.so").unlink()

        self.shared_library(self.prefix / "lib", "libavformat", "GPL version 2 or later")
        refused = aac_library.discover(self.env)
        self.assertEqual(refused.flags, [])
        self.assertEqual(refused.rejection, "libavformat reports b'GPL version 2 or later'")
        lib = self.build_audio("refused", refused)
        self.assertEqual(self.available(lib), "0")
        self.assertNotIn("libav", self.command("readelf", "-d", lib))

    def test_false_final_conditional_does_not_hide_the_prefix_or_require_a_decoder(self):
        conditional = '[ -f "$HOME/.config/nashi/env" ] && . "$HOME/.config/nashi/env"\n'
        self.setting.write_text(conditional)
        self.assertEqual(aac_library.discover(self.env), aac_library.Decoder({"prefix": ""}, []))

        self.install()
        self.setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{self.prefix}"\n' + conditional)
        decoder = aac_library.discover(self.env)
        self.assertEqual(decoder.key["prefix"], str(self.prefix))
        self.assertTrue(decoder.flags)

    def test_invalid_host_file_is_rejected(self):
        for create in (self.setting.mkdir, lambda: self.setting.symlink_to(self.home / "missing"),
                       lambda: os.mkfifo(self.setting)):
            with self.subTest(create=create):
                create()
                with self.assertRaisesRegex(aac_library.Error, r"cannot read .*\.nashi\.env"):
                    aac_library.discover(self.env)
                self.setting.rmdir() if self.setting.is_dir() else self.setting.unlink()

    def test_key_tracks_file_contents_and_current_setting(self):
        self.install()
        self.setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{self.prefix}"\n')
        original = aac_library.discover(self.env)
        path = self.pc / "libavcodec.pc"
        with path.open("a") as stream:
            stream.write("# Changed package metadata\n")
        changed = aac_library.discover(self.env)
        self.assertEqual(changed.flags, original.flags)
        self.assertNotEqual(changed.key, original.key)
        self.setting.unlink()
        self.assertEqual(aac_library.discover(self.env).key, {"prefix": ""})

    def test_sourcing_env_again_keeps_the_shared_and_audio_build_inputs(self):
        self.install()

        def inputs(times):
            check = (
                "import json, runpy; build = runpy.run_path('tools/build'); "
                "print(json.dumps([build['build_tools']('/unused/swiftc'), build['discover_aac']().key]))"
            )
            command = " && ".join([". harness/env.sh"] * times + ['exec "$@"'])
            return json.loads(self.command("bash", "-c", command, "aac-test", sys.executable, "-B", "-c", check))

        without_tools, without_aac = inputs(1)
        self.setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{self.prefix}"\n')
        once = inputs(1)
        self.assertEqual(once, inputs(3))
        self.assertEqual(once[0], without_tools)
        self.assertNotEqual(once[1], without_aac)

    def test_configured_package_entry_must_be_regular(self):
        self.install()
        self.setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{self.prefix}"\n')
        path = self.pc / "libavutil.pc"
        path.unlink()
        for make_entry in (path.mkdir, lambda: os.mkfifo(path)):
            with self.subTest(entry=make_entry):
                make_entry()
                with self.assertRaisesRegex(aac_library.Error, "libavutil[.]pc is not a regular file"):
                    aac_library.discover(self.env)
                path.rmdir() if path.is_dir() else path.unlink()

    def test_prefix_does_not_modify_other_pkg_config_queries(self):
        self.install()
        self.setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{self.prefix}"\n')
        aac_library.discover(self.env)
        result = subprocess.run(["pkg-config", "--exists", *aac_library.PACKAGES], env=self.env,
                                check=False, timeout=HANG_LIMIT)
        self.assertEqual(result.returncode, 1)

    def test_unconfigured_prefix_uses_the_normal_pkg_config_search(self):
        self.install()
        env = dict(self.env, PKG_CONFIG_LIBDIR=str(self.pc))
        decoder = aac_library.discover(env)
        self.assertEqual(decoder.key["prefix"], "")
        self.assertEqual(decoder.rejection, "")
        self.assertIn("-DNASHI_HAVE_AAC", decoder.flags)
        self.assertEqual(self.available(self.build_audio("default-search", decoder)), "1")


if __name__ == "__main__":
    unittest.main()
