# SPDX-License-Identifier: Apache-2.0
"""How many threads the compilers of a build may use, under the limits of the process.

The number is the smallest of: the CPUs the process may run on, the CPU quota of its cgroup and of
every cgroup above it in whole CPUs, one for each THREAD_MEMORY of the memory limit of those cgroups
and of the address space, one for each THREAD_TASKS of their limit of tasks (harness/limited sets
NASHI_MEM_MAX and NASHI_TASKS_MAX), NASHI_COMPILER_THREADS when it is set, and at least one.
Sources/ObjCRuntime/build-frameworks and Sources/UIKit/build-module take it from here.
"""
import os
import re
import resource

# The memory a compiler thread is given room for. A file of Foundation takes about 220 MiB in its
# frontend, FoundationEssentials compiled whole about 1.4 GiB with one thread, and the tests of the
# package build the frameworks in three of their targets at once, in the limits of one command.
THREAD_MEMORY = 1024 ** 3
# The tasks a compiler thread is given room for under a limit of tasks (pids.max counts threads): the
# thread, the frontend and the driver it runs in, and the thread of a tool that waits for them.
THREAD_TASKS = 4
CGROUPS, PROC_CGROUP = "/sys/fs/cgroup", "/proc/self/cgroup"


class Refused(Exception):
    pass


def cgroup_limit(directory, name):
    """The limit a file of a cgroup states: a number, or None for `max` or a controller that is not
    enabled there (no such file). `cpu.max` gives the quota in whole CPUs, rounded down."""
    path = os.path.join(directory, name)
    try:
        with open(path) as f:
            words = f.read().split()
    except FileNotFoundError:
        return None
    except OSError as error:
        raise Refused("%s cannot be read: %s" % (path, error.strerror))
    def number(word):
        return re.match(r"[0-9]{1,20}\Z", word) is not None
    if name == "cpu.max" and len(words) == 2 and number(words[1]) and int(words[1]) > 0 and (words[0] == "max" or number(words[0])):
        return None if words[0] == "max" else int(words[0]) // int(words[1])
    if name in ("memory.max", "pids.max") and len(words) == 1 and (words[0] == "max" or number(words[0])):
        return None if words[0] == "max" else int(words[0])
    raise Refused("%s is not a limit: %r" % (path, " ".join(words)[:80]))


def allowed_threads(cpus=None, address_space=None, membership=PROC_CGROUP, hierarchy=CGROUPS):
    """How many threads the compilers may use (the module's rule). The CPUs, the address space, the
    file that names the cgroup and the top of the hierarchy are this process's unless given."""
    limits = [len(os.sched_getaffinity(0)) if cpus is None else cpus]
    asked = os.environ.get("NASHI_COMPILER_THREADS")
    if asked is not None:
        if not re.match(r"[1-9][0-9]{0,5}\Z", asked):
            raise Refused("NASHI_COMPILER_THREADS is %r, not a positive integer" % asked[:40])
        limits.append(int(asked))
    memory, tasks = [], []
    soft = resource.getrlimit(resource.RLIMIT_AS)[0] if address_space is None else address_space
    if soft != resource.RLIM_INFINITY:
        memory.append(soft)
    try:
        with open(membership) as f:
            unified = [line.rstrip("\n")[3:] for line in f if line.startswith("0::")]
    except OSError as error:
        raise Refused("%s cannot be read: %s" % (membership, error.strerror))
    if len(unified) > 1 or (unified and not unified[0].startswith("/")):
        raise Refused("%s names no one cgroup of the unified hierarchy" % membership)
    if unified:
        directory = os.path.normpath(hierarchy + unified[0])
        while directory.startswith(hierarchy + "/"):
            for name, kept in (("cpu.max", limits), ("memory.max", memory), ("pids.max", tasks)):
                value = cgroup_limit(directory, name)
                if value is not None:
                    kept.append(value)
            directory = os.path.dirname(directory)
    limits += [size // THREAD_MEMORY for size in memory] + [count // THREAD_TASKS for count in tasks]
    return max(1, min(limits))
