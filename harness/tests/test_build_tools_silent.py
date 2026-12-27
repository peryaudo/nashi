# SPDX-License-Identifier: Apache-2.0
"""The normal build requires silent framework tools whenever it runs them."""
import json
import os
from pathlib import Path
import runpy
import shlex
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import sys

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

ROOT = Path(__file__).resolve().parents[2]
FRAMEWORKS = "Sources/ObjCRuntime/build-frameworks"
UIKIT = "Sources/UIKit/build-module"


class BuildToolsSilentTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-build-tools-")
        self.addCleanup(scratch.cleanup)
        self.tree = Path(scratch.name)
        subprocess.run(["git", "init", "-q"], cwd=self.tree, check=True, timeout=HANG_LIMIT)
        for name in ("tools/build", "harness/aac_library.py", "harness/checkout_env.py", "harness/target_modules.py", "harness/build_units.py",
                     "harness/build_kind.py", "harness/optional_libraries.py", "harness/first_build.py", "harness/relocation.py", "harness/compiler_threads.py",
                     "toolchain/SWIFT_VERSION"):
            destination = self.tree / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / name, destination)
        (self.tree / "ThirdParty").mkdir()
        inventory = runpy.run_path(str(self.tree / "harness/target_modules.py"))
        self.target_modules = inventory["TARGET_SWIFT_MODULES"] + inventory["TARGET_EXECUTABLES"]
        for module in ("ImageIO", "CoreFoundation", "QuartzCore", *self.target_modules):
            (self.tree / "Sources" / module).mkdir(parents=True)
        (self.tree / "Sources/NashiHost/Swift").mkdir()
        self.script("fake-swiftc", 'for arg in "$@"; do if [ "${output:-}" = yes ]; then touch "$arg"; exit 0; fi; if [ "$arg" = -o ]; then output=yes; fi; done; exit 1\n')
        self.script("harness/limited", 'printf "limiter notice\\n" >&2\n'
                    'if [ "$1" = swift ]; then exit 0; fi\nexec "$@"\n')
        self.script("tools/build-harfbuzz", "printf '%s\\n' '{\"swiftc_flags\":[],\"link_flags\":[]}'\n")
        flags = dict(version=1, triple="stand-in", swiftc=str(self.tree / "fake-swiftc"), clang="/bin/true",
                     swiftc_flags=[], clang_flags=[], link_flags=[])
        stamp = ('import json, sys; sys.path.insert(0, "harness"); import build_units; '
                 'print(build_units.digest(json.load(open(sys.argv[1]))["aac"]["key"]), end="")')
        self.script(FRAMEWORKS, 'mkdir -p "$2/lib"\n'
                    'touch "$2/lib/libNashiAudio.so"\n'
                    f'python3 -B -c {shlex.quote(stamp)} "$4" > "$2/aac-input"\n'
                    f"""printf '%s\\n' '{json.dumps(flags)}' > "$2/flags.json"\n""")
        with (self.tree / FRAMEWORKS).open("a") as file:
            file.write('if pkg-config --exists libheif; then present=true; else [ "$?" = 1 ]; present=false; fi\n'
                       """printf '{"version":1,"libraries":{"libheif":%s}}\\n' "$present" > "$2/optional-libraries.json"\n""")
        self.script(UIKIT, 'mkdir -p "$4"\n'
                    f"""printf '%s\\n' '{json.dumps(flags)}' > "$4/flags.json"\n""")
        probekit = self.tree / "conformance/ProbeKit/Linux/target.py"
        probekit.parent.mkdir(parents=True)
        probekit.write_text("pass\n")

    def script(self, name, body):
        path = self.tree / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("#!/bin/sh\nset -eu\n" + body)
        path.chmod(0o755)

    def build(self, status, env=None):
        done = subprocess.run(["python3", "tools/build", "--json", "--cpus", "1"],
                              cwd=self.tree, capture_output=True, text=True, timeout=HANG_LIMIT, env=env)
        self.assertEqual(done.returncode, status, done.stdout + done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(report["ok"], status == 0)
        self.assertEqual(report["target_ok"], status == 0)
        return report, Path(report["log"]).read_bytes()

    def test_silent_build_then_reuses_current_output(self):
        _, log = self.build(0)
        self.assertIn(f"$ {self.tree / FRAMEWORKS} --out ".encode(), log)
        self.assertIn(f"$ {self.tree / UIKIT} --frameworks ".encode(), log)
        self.assertIn(b"\nlimiter notice\n", log)
        commands = [line for line in log.splitlines() if line.startswith(b"$ ")]
        ordered = [next(i for i, line in enumerate(commands) if marker in line) for marker in (
            FRAMEWORKS.encode(), b"-module-name Symbols", b"-module-name CoreImage", b"--module QuartzCore",
            b"--frameworks " + str(self.tree / ".build/nashi-target/QuartzCore").encode(),
            b"-module-name Combine", b"-module-name CoreText", b"-module-name SwiftUI",
            b"-module-name SwiftData", b"-module-name UserNotifications", b"-module-name AVFAudio ", b"-module-name AVFoundation",
            b"-module-name Network", b"-module-name Security", b"-module-name CryptoKit", b"-module-name DeviceCheck",
            b"-module-name NashiHost", b"-module-name nashi ")]
        self.assertEqual(ordered, sorted(set(ordered)))
        self.assertTrue((self.tree / ".build/nashi-target/bin/nashi").is_file())
        _, log = self.build(0)
        self.assertNotIn(FRAMEWORKS.encode(), log)
        self.assertNotIn(UIKIT.encode(), log)

    def test_library_availability_invalidates_the_current_target(self):
        config = self.tree / "optional-config"
        wrapper = self.tree / "bin/pkg-config"
        real = shutil.which("pkg-config")
        self.assertIsNotNone(real)
        self.script("bin/pkg-config", 'if [ "$*" = "--exists libheif" ]; then\n'
                    '    [ -f ' + shlex.quote(str(config)) + ' ]; exit $?\n'
                    'fi\nexec ' + shlex.quote(real) + ' "$@"\n')
        env = dict(os.environ, PATH=str(wrapper.parent) + os.pathsep + os.environ["PATH"])
        record = self.tree / ".build/nashi-target/frameworks/optional-libraries.json"
        for present in (True, False, True):
            with self.subTest(present=present):
                if present:
                    config.touch()
                else:
                    config.unlink()
                _, log = self.build(0, env)
                self.assertIn(FRAMEWORKS.encode(), log)
                self.assertEqual(json.loads(record.read_text()), {"version": 1, "libraries": {"libheif": present}})
                _, log = self.build(0, env)
                self.assertNotIn(FRAMEWORKS.encode(), log)

    def test_png_flags_reach_nashi_host(self):
        _, log = self.build(0)
        command = next(line.decode().split() for line in log.splitlines() if b"-module-name NashiHost" in line)
        pairs = list(zip(command, command[1:]))
        cflags = shlex.split(subprocess.check_output(["pkg-config", "--cflags", "libpng", "zlib"], text=True))
        libraries = shlex.split(subprocess.check_output(["pkg-config", "--libs", "libpng", "zlib"], text=True))
        self.assertTrue(libraries)
        for flag in cflags:
            self.assertIn(("-Xcc", flag), pairs)
        for library in libraries:
            self.assertIn(library, command)
        self.assertIn(("-I", str(self.tree / "Sources/NashiHost/PNG")), pairs)

    def test_text_flags_reach_only_coretext(self):
        self.assertIn("CoreText", self.target_modules)
        private = dict(swiftc_flags=["-I", "private-harfbuzz", "-Xcc", "-Iprivate-freetype"],
                       link_flags=["-lnashi-harfbuzz", "-lfreetype"])
        self.script("tools/build-harfbuzz", "printf '%s\\n' " + shlex.quote(json.dumps(private)) + "\n")
        _, log = self.build(0)
        for module in self.target_modules:
            commands = [line.decode().split() for line in log.splitlines()
                        if ("-module-name " + module + " ").encode() in line]
            self.assertEqual(len(commands), 1, module)
            command = commands[0]
            for flag in ("private-harfbuzz", "-Iprivate-freetype", "-lnashi-harfbuzz", "-lfreetype"):
                self.assertEqual(flag in command, module == "CoreText", (module, flag))
        flags = json.loads((self.tree / ".build/nashi-target/flags.json").read_text())
        for value in ("private-harfbuzz", "-Iprivate-freetype", "-lnashi-harfbuzz", "-lfreetype"):
            for key in ("swiftc_flags", "clang_flags", "link_flags"):
                self.assertNotIn(value, flags[key])

    def test_libcrypto_interface_is_linked_to_cryptokit_alone(self):
        self.assertIn("CryptoKit", self.target_modules)
        interface = self.tree / "Sources/CryptoKit/Crypto"
        interface.mkdir()
        (interface / "shim.c").write_text("")
        _, log = self.build(0)
        for module in self.target_modules:
            commands = [line.decode().split() for line in log.splitlines()
                        if ("-module-name " + module + " ").encode() in line]
            self.assertEqual(len(commands), 1, module)
            self.assertEqual("-lNashiCrypto" in commands[0], module == "CryptoKit", module)

    def test_malformed_text_flags_fail_coretext_build(self):
        self.script("tools/build-harfbuzz", "printf '%s\\n' '{\"swiftc_flags\":[]}'\n")
        report, log = self.build(3)
        self.assertIn("invalid private compiler flags", report["tail"])
        self.assertNotIn(b"-module-name CoreText", log)

    def test_missing_png_dependency_fails_the_build(self):
        env = dict(os.environ, PKG_CONFIG_LIBDIR=str(self.tree / "absent"), PKG_CONFIG_PATH="")
        report, log = self.build(3, env=env)
        self.assertIn("pkg-config --cflags libpng zlib ended with status", report["tail"])
        self.assertNotIn(b"-module-name NashiHost", log)

    def test_either_tool_fails_on_output_to_either_stream(self):
        for tool in (FRAMEWORKS, UIKIT):
            for stream in (1, 2):
                with self.subTest(tool=tool, stream=stream):
                    path = self.tree / tool
                    original = path.read_text()
                    try:
                        self.script(tool, f"printf 'stand-in output\\n' >&{stream}\n")
                        report, log = self.build(3)
                    finally:
                        path.write_text(original)
                    self.assertIn(b"\nstand-in output\n", log)
                    self.assertIn(f"tools/build: error: {tool} ended with status 0 but wrote output:\n"
                                  "stand-in output\n", report["tail"])

    def test_single_byte_without_newline_fails(self):
        self.script(FRAMEWORKS, "printf ' ' >&2\n")
        report, log = self.build(3)
        self.assertIn(b"\n \n", log)
        self.assertIn(f"{FRAMEWORKS} ended with status 0 but wrote output:\n \n", report["tail"])

    def test_nonzero_status_keeps_existing_diagnostic(self):
        self.script(UIKIT, "printf 'stand-in failure\\n' >&2\nexit 7\n")
        report, log = self.build(3)
        self.assertIn(b"\nstand-in failure\n", log)
        self.assertIn(f"tools/build: error: {UIKIT} ended with status 7\n", report["tail"])


# What Sources/ImageIO/Codecs/heif.h names of libheif, declared for a compiler and never linked: the
# program under test calls none of it.
STAND_IN_HEIF = """#include <stddef.h>
#include <stdint.h>
static inline unsigned heif_get_version_number(void) { return 1; }
typedef uint32_t heif_item_id;
enum heif_error_code { heif_error_Ok };
struct heif_error { enum heif_error_code code; };
enum heif_colorspace { heif_colorspace_RGB };
enum heif_chroma { heif_chroma_interleaved_RGBA, heif_chroma_interleaved_RRGGBB_BE };
enum heif_channel { heif_channel_interleaved };
struct heif_context;
struct heif_image;
struct heif_image_handle;
struct heif_color_profile_nclx { int color_primaries, transfer_characteristics; };
struct heif_context *heif_context_alloc(void);
void heif_context_free(struct heif_context *);
struct heif_error heif_context_read_from_memory_without_copy(struct heif_context *, const void *, size_t, const void *);
int heif_context_get_number_of_top_level_images(struct heif_context *);
int heif_context_get_list_of_top_level_image_IDs(struct heif_context *, heif_item_id *, int);
struct heif_error heif_context_get_primary_image_ID(struct heif_context *, heif_item_id *);
struct heif_error heif_context_get_image_handle(struct heif_context *, heif_item_id, struct heif_image_handle **);
void heif_image_handle_release(const struct heif_image_handle *);
int heif_image_handle_get_width(const struct heif_image_handle *);
int heif_image_handle_get_height(const struct heif_image_handle *);
int heif_image_handle_get_luma_bits_per_pixel(const struct heif_image_handle *);
int heif_image_handle_has_alpha_channel(const struct heif_image_handle *);
int heif_image_handle_is_premultiplied_alpha(const struct heif_image_handle *);
size_t heif_image_handle_get_raw_color_profile_size(const struct heif_image_handle *);
struct heif_error heif_image_handle_get_raw_color_profile(const struct heif_image_handle *, void *);
struct heif_error heif_image_handle_get_nclx_color_profile(const struct heif_image_handle *, struct heif_color_profile_nclx **);
void heif_nclx_color_profile_free(struct heif_color_profile_nclx *);
struct heif_error heif_decode_image(const struct heif_image_handle *, struct heif_image **, enum heif_colorspace, enum heif_chroma, const void *);
const uint8_t *heif_image_get_plane_readonly(const struct heif_image *, enum heif_channel, int *);
int heif_image_get_width(const struct heif_image *, enum heif_channel);
int heif_image_get_height(const struct heif_image *, enum heif_channel);
void heif_image_release(const struct heif_image *);
"""


class OptionalLibraryTests(unittest.TestCase):
    """The optional libheif (ADR-0389), with and without it, whatever this machine has."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-optional-")
        self.addCleanup(scratch.cleanup)
        self.scratch = Path(scratch.name)
        framework = runpy.run_path(str(ROOT / FRAMEWORKS))
        self.flags, self.failed = framework["optional_pkg_config_flags"], framework["Failed"]

    def found(self, **environment):
        only = {"PKG_CONFIG_LIBDIR": str(self.scratch), "PKG_CONFIG_PATH": "", **environment}
        with patch.dict(os.environ, only):
            return self.flags("libheif", HANG_LIMIT)

    def test_a_library_pkg_config_does_not_find_is_left_out(self):
        self.assertIsNone(self.found())

    def test_a_library_pkg_config_finds_gives_its_flags(self):
        (self.scratch / "libheif.pc").write_text(
            "Name: libheif\nDescription: stand-in\nVersion: 1\nCflags: -I/stand-in\nLibs: -lheif\n")
        self.assertEqual(self.found(), (["-I/stand-in"], ["-lheif"]))

    def test_a_pkg_config_that_cannot_answer_fails_the_build(self):
        with self.assertRaisesRegex(self.failed, "pkg-config --exists libheif"):
            self.found(PATH=str(self.scratch))
        (self.scratch / "pkg-config").write_text("#!/bin/sh\nexit 2\n")
        (self.scratch / "pkg-config").chmod(0o755)
        with self.assertRaisesRegex(self.failed, "exited with status 2"):
            self.found(PATH=str(self.scratch))

    def test_the_interface_says_whether_it_was_built_with_the_library(self):
        header = ROOT / "Sources/ImageIO/Codecs/heif.h"
        include = self.scratch / "include/libheif"
        include.mkdir(parents=True)
        (include / "heif.h").write_text(STAND_IN_HEIF)
        program = self.scratch / "main.c"
        program.write_text('#include <stdio.h>\n#include "%s"\n'
                           'int main(void) { printf("%%d", nashi_heif_present()); return 0; }\n' % header)
        for defines, said in (([], "0"), (["-DNASHI_HAVE_LIBHEIF", "-I", str(include.parent)], "1")):
            built = self.scratch / ("present-" + said)
            subprocess.run(["cc", "-Wall", "-Werror", *defines, str(program), "-o", str(built)],
                           check=True, timeout=HANG_LIMIT)
            self.assertEqual(subprocess.check_output([str(built)], text=True, timeout=HANG_LIMIT), said)


class CoreGraphicsDependencyTests(unittest.TestCase):
    def test_raster_flags_reach_target_core_graphics(self):
        build = runpy.run_path(str(ROOT / FRAMEWORKS))["build"]
        with tempfile.TemporaryDirectory(prefix="nashi-graphics-build-") as scratch:
            scratch = Path(scratch)
            compiler = scratch / "swiftc"
            for tool in (compiler, scratch / "clang"):
                tool.touch()
                tool.chmod(0o755)
            foundation = scratch / "Foundation"
            foundation.mkdir()
            shaper = scratch / "tools/build-harfbuzz"
            shaper.parent.mkdir()
            flags = {"swiftc_flags": ["stand-in-compile"], "link_flags": ["-lstand-in"]}
            shaper.write_text("#!/bin/sh\necho " + shlex.quote(json.dumps(flags)) + "\n")
            shaper.chmod(0o755)
            engine = scratch / "ThirdParty/clipper2"
            (engine / "include/clipper2").mkdir(parents=True)
            (engine / "src").mkdir()
            (engine / "src/clipper.engine.cpp").touch()
            commands = []

            # Drive the real framework build planner and its Swift compile command.
            # Substitute the unrelated framework builds, the shaper's and the sources of Clipper2,
            # and capture compiler invocations.
            with patch.dict(build.__globals__, ROOT=str(scratch), official_unicode=lambda _: None,
                            derived_sources=lambda _: {module: [] for module in build.__globals__["DERIVED_MODULES"]},
                            allowed_threads=lambda: 1, stage_headers=lambda *_: None,
                            build_objc4=lambda *_: None, value_types=lambda *_: [],
                            build_public_suffix_library=lambda *_: None,
                            run=lambda command, timeout: commands.append(command)):
                build(str(scratch / "out"), str(compiler), 120, str(ROOT / "ThirdParty"),
                      None, str(foundation), None, str(ROOT / "Sources"))

            shaped = [invocation for invocation in commands
                      if ("-module-name", "NashiFontBackend") in zip(invocation, invocation[1:])]
            self.assertEqual(len(shaped), 1)
            self.assertIn("stand-in-compile", shaped[0])
            self.assertIn("-lstand-in", shaped[0])

            graphics = [command for command in commands
                        if ("-module-name", "CoreGraphics") in zip(command, command[1:])]
            self.assertEqual(len(graphics), 1)
            command = graphics[0]
            imageio = [invocation for invocation in commands
                       if ("-module-name", "ImageIO") in zip(invocation, invocation[1:])]
            self.assertEqual(len(imageio), 1)
            self.assertLess(commands.index(command), commands.index(imageio[0]))
            self.assertIn(str(ROOT / "Sources/ImageIO/ImageIO.swift"), imageio[0])
            foundation = [invocation for invocation in commands
                          if ("-module-name", "Foundation") in zip(invocation, invocation[1:])]
            core_foundation = [invocation for invocation in commands
                               if ("-module-name", "CoreFoundation") in zip(invocation, invocation[1:])]
            self.assertEqual(len(foundation), 1)
            self.assertEqual(len(core_foundation), 1)
            self.assertLess(commands.index(command), commands.index(core_foundation[0]))
            self.assertLess(commands.index(foundation[0]), commands.index(core_foundation[0]))
            self.assertIn(str(ROOT / "Sources/CoreFoundation/CoreFoundation.swift"), core_foundation[0])
            self.assertEqual(command[0], str(compiler))
            pairs = list(zip(command, command[1:]))
            for package, directory in (("freetype2", "FreeType"), ("pixman-1", "Pixman")):
                with self.subTest(package=package):
                    cflags = shlex.split(subprocess.check_output(
                        ["pkg-config", "--cflags", package], text=True, timeout=HANG_LIMIT))
                    libraries = shlex.split(subprocess.check_output(
                        ["pkg-config", "--libs", package], text=True, timeout=HANG_LIMIT))
                    self.assertTrue(cflags)
                    self.assertTrue(libraries)
                    self.assertIn(("-I", str(ROOT / "Sources/CoreGraphics" / directory)), pairs)
                    for flag in cflags:
                        self.assertIn(("-Xcc", flag), pairs)
                    for flag in libraries:
                        self.assertIn(flag, command)


class AppleICULocaleSourceTests(unittest.TestCase):
    def setUp(self):
        framework = runpy.run_path(str(ROOT / FRAMEWORKS))
        self.locale_sources = framework["apple_icu_locale_sources"]
        self.failed = framework["Failed"]
        scratch = tempfile.TemporaryDirectory(prefix="nashi-icu-sources-")
        self.addCleanup(scratch.cleanup)
        self.directory = Path(scratch.name) / "unit"
        self.directory.mkdir()
        (self.directory / "root.txt").touch()

    def test_collects_locale_files_in_order(self):
        for name in ("mr.txt", "en_GB.txt", "LOCALE_DEPS.json"):
            (self.directory / name).touch()
        self.assertEqual(self.locale_sources(self.directory), ["en_GB.txt", "mr.txt", "root.txt"])

    def test_rejects_links_fifos_and_directories_with_locale_filenames(self):
        cases = (
            lambda path: path.symlink_to("root.txt"),
            os.mkfifo,
            Path.mkdir,
        )
        for create in cases:
            with self.subTest(create=create):
                path = self.directory / "en.txt"
                create(path)
                with self.assertRaisesRegex(self.failed, r"en\.txt is not a regular file$"):
                    self.locale_sources(self.directory)
                if path.is_dir():
                    path.rmdir()
                else:
                    path.unlink()

    def test_rejects_hidden_files_and_case_only_duplicates(self):
        hidden = self.directory / ".en.txt"
        hidden.touch()
        with self.assertRaisesRegex(self.failed, r"\.en\.txt is not an ICU locale source$"):
            self.locale_sources(self.directory)
        hidden.unlink()
        for name in ("en_GB.txt", "en_gb.txt"):
            (self.directory / name).touch()
        with self.assertRaisesRegex(self.failed, r"needs a root locale and unique locale names$"):
            self.locale_sources(self.directory)

    def test_rejects_missing_root_and_a_link_in_place_of_the_directory(self):
        (self.directory / "root.txt").unlink()
        with self.assertRaisesRegex(self.failed, r"needs a root locale and unique locale names$"):
            self.locale_sources(self.directory)
        link = self.directory.with_name("rbnf")
        link.symlink_to(self.directory)
        with self.assertRaisesRegex(self.failed, r"rbnf is not a directory$"):
            self.locale_sources(link)


if __name__ == "__main__":
    unittest.main()
