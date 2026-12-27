# SPDX-License-Identifier: Apache-2.0
"""Find the optional shared FFmpeg AAC libraries (docs/spec/toolchain/optional-codecs.md)."""
import ctypes
import hashlib
import os
from pathlib import Path
import shlex
import stat
import subprocess
import sys
from typing import NamedTuple

PACKAGES = ("libavutil", "libswresample", "libavcodec", "libavformat")
LICENSES = ("LGPL version 2.1 or later", "LGPL version 3 or later")
TOOL_TIMEOUT = 30


class Error(ValueError):
    pass


class Decoder(NamedTuple):
    key: dict
    flags: list
    rejection: str = ""


def run(command, env, *, missing=False):
    result = subprocess.run(command, env=env, check=False, capture_output=True, text=True,
                            stdin=subprocess.DEVNULL, timeout=TOOL_TIMEOUT)
    if missing and result.returncode == 1:
        return None
    if result.returncode:
        raise Error(f"{command[0]} exited with status {result.returncode}: {result.stderr.strip()}")
    return result.stdout


def host_prefix(env):
    # Read a fresh shell setting. The dispatcher may have inherited an earlier value or no value.
    return run(["bash", "--noprofile", "--norc", "-c",
                'unset NASHI_AAC_LIBRARY_PREFIX; '
                'if [[ -e ~/.nashi.env || -L ~/.nashi.env ]]; then '
                'if [[ ! -f ~/.nashi.env || ! -r ~/.nashi.env ]]; then '
                'printf "cannot read %s\\n" ~/.nashi.env >&2; exit 1; fi; '
                'source ~/.nashi.env >&2 || :; fi; '
                'printf "%s" "${NASHI_AAC_LIBRARY_PREFIX-}"'],
               {key: value for key, value in env.items() if key != "BASH_ENV"})


def digest_file(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def regular(path):
    try:
        mode = path.stat().st_mode
    except FileNotFoundError:
        return False
    if not stat.S_ISREG(mode):
        raise Error(f"{path} is not a regular file")
    return True


def discover(env=None):
    try:
        return discover_in(dict(os.environ if env is None else env))
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        raise Error(str(error)) from error


def discover_in(env):
    prefix = host_prefix(env)
    if prefix and not Path(prefix).is_absolute():
        raise Error("NASHI_AAC_LIBRARY_PREFIX must be an absolute directory")
    key = {"prefix": prefix}
    pkg_env = dict(env, PKG_CONFIG_ALLOW_SYSTEM_CFLAGS="1", PKG_CONFIG_ALLOW_SYSTEM_LIBS="1")
    explicit = []
    if prefix:
        pkg_dir = Path(prefix) / "lib/pkgconfig"
        explicit = [regular(pkg_dir / (package + ".pc")) for package in PACKAGES]
        pkg_env["PKG_CONFIG_PATH"] = os.pathsep.join(
            filter(None, (str(pkg_dir), env.get("PKG_CONFIG_PATH"))))
    found = run(["pkg-config", "--cflags", "--libs", *PACKAGES], pkg_env, missing=not (explicit and all(explicit)))
    if found is None:
        return Decoder(key, [])
    flags = shlex.split(found)
    includes = list(dict.fromkeys(Path(flag[2:]) for flag in flags if flag.startswith("-I")))
    directories = list(dict.fromkeys(Path(flag[2:]) for flag in flags if flag.startswith("-L")))
    libraries = []
    for package in PACKAGES:
        if "-l" + package[3:] not in flags:
            raise Error(f"pkg-config did not name -l{package[3:]}")
        path = next((directory / (package + ".so") for directory in directories
                     if regular(directory / (package + ".so"))), None)
        if path is None:
            return Decoder(key, [], f"{package} has no shared library")
        libraries.append(path)
    # Load only in a child. The build and asset tools must not retain these libraries.
    library_dirs = list(dict.fromkeys(str(path.parent) for path in libraries))
    probe_env = dict(env, LD_LIBRARY_PATH=os.pathsep.join(library_dirs))
    rejected = run([sys.executable, "-B", __file__, *map(str, libraries)], probe_env).strip()
    # Hash only files read by the AAC build. Hash targets as well when an installation uses links.
    inputs = set(libraries)
    pc_dirs = [directory / "pkgconfig" for directory in directories]
    if prefix:
        pc_dirs.append(Path(prefix) / "lib/pkgconfig")
    for package in PACKAGES:
        inputs.update(directory / (package + ".pc") for directory in pc_dirs
                      if regular(directory / (package + ".pc")))
        for directory in includes:
            headers = directory / package
            if headers.is_dir():
                inputs.update(path for path in headers.rglob("*.h") if regular(path))
    key.update(flags=flags, files={str(path): digest_file(path) for path in sorted(inputs)}, rejection=rejected)
    if rejected:
        return Decoder(key, [], rejected)
    link = list(map(str, libraries))
    for directory in library_dirs:
        link += ["-Xlinker", "-rpath", "-Xlinker", directory]
    return Decoder(key, ["-DNASHI_HAVE_AAC", *("-I" + str(path) for path in includes), *link])


def check_licenses(paths):
    failures = []
    loaded = []
    for package, path in zip(PACKAGES, paths, strict=True):
        try:
            library = ctypes.CDLL(path)
            loaded.append(library)
            license_of = getattr(library, package[3:] + "_license")
            license_of.argtypes = []
            license_of.restype = ctypes.c_char_p
            answer = license_of()
            if answer not in tuple(license.encode() for license in LICENSES):
                failures.append(f"{package} reports {answer!r}")
        except (OSError, AttributeError) as error:
            failures.append(f"{package}: {error}")
    return "; ".join(failures).replace("\n", " ").replace("\r", " ")


if __name__ == "__main__":
    print(check_licenses(sys.argv[1:]))
