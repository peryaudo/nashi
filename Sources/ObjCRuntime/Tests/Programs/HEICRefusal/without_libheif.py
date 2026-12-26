# SPDX-License-Identifier: Apache-2.0
"""Makes ImageIO anew in a copy of a build of the frameworks, by build-frameworks itself, with a
pkg-config that does not find libheif (ADR-0389). The other units are taken as the copy has them.

Usage: without_libheif.py <build-frameworks> <built> <out>
"""
import importlib.machinery
import importlib.util
import os
import shlex
import shutil
import sys
import types

tool, built, out = sys.argv[1:]
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("nashi_build_frameworks", tool)
framework = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
loader.exec_module(framework)

shutil.copytree(built, out, symlinks=True)
library = os.path.join(out, "lib", "libImageIO.so")
os.remove(library)

hidden = out + "-pkg-config"
os.mkdir(hidden)
wrapper = os.path.join(hidden, "pkg-config")
with open(wrapper, "w") as f:
    f.write('#!/bin/sh\nfor word; do [ "$word" = libheif ] && exit 1; done\nexec %s "$@"\n'
            % shlex.quote(shutil.which("pkg-config")))
os.chmod(wrapper, 0o755)
os.environ["PATH"] = hidden + os.pathsep + os.environ["PATH"]


def unit(name, *, build, outputs, **rest):
    if name != "frameworks.ImageIO":
        build = lambda trace: None
    return types.SimpleNamespace(build=build, outputs=tuple(outputs), command=list(rest["command"]))


framework.build_units = lambda: types.SimpleNamespace(Unit=unit)
framework.empty = lambda directory: None
sys.argv = [tool, "--out", out, "--timeout", "3600"]
status = framework.main()
if status == 0 and not os.path.isfile(library):
    sys.exit("without_libheif.py: build-frameworks made no %s" % library)
sys.exit(status)
