# SPDX-License-Identifier: Apache-2.0
"""Keeps the path of a worktree out of what a build links (harness/target-reuse.md, "At another
path")."""
import os


def below(path, top):
    return os.path.commonpath([os.path.abspath(path), top]) == top


def relocatable(command, output, top):
    """`command`, a swiftc run in `top` that links `output`, with every runtime search path below
    `top` written from the place of `output`, the one the compiler adds for a resource directory
    there included, and every Swift source below `top` named from `top`: the compiler puts the
    length of a source's name into the code."""
    def from_output(path):
        # A search path that is written from the binary already is no path of the file system.
        if not os.path.isabs(path) or not below(path, top):
            return path
        relative = os.path.relpath(path, os.path.dirname(output))
        return "$ORIGIN" if relative == "." else os.path.join("$ORIGIN", relative)

    made = [os.path.relpath(word, top) if word.endswith(".swift") and os.path.isabs(word) and below(word, top) else word
            for word in command]
    for index in range(3, len(made)):
        if made[index - 3:index] == ["-Xlinker", "-rpath", "-Xlinker"]:
            made[index] = from_output(made[index])
    if "-resource-dir" in made:
        resources = made[made.index("-resource-dir") + 1]
        if below(resources, top):
            made[1:1] = ["-no-toolchain-stdlib-rpath", "-Xlinker", "-rpath", "-Xlinker", from_output(os.path.join(resources, "nashi"))]
    return made


def prefix_map(top):
    """The option with which clang writes the files below `top` without it."""
    return "-ffile-prefix-map=%s=." % top
