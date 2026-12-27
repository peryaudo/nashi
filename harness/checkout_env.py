# SPDX-License-Identifier: Apache-2.0
# Keep implicit Clang modules local because each checkout stages its own compiler resource directory.
import os
import sys

# The worktrees whose unit tests or self-tests a process runs under, one root on each line. The
# tools that take a lock `make check` holds while those tests run refuse such a root, since a test
# that started one could only wait for it (ADR-0345).
TESTS_OF = "NASHI_TESTS_OF"
LANDING_STATE = "NASHI_LANDING_CHECK_STATE"
LANDING_SIGNAL = "NASHI_LANDING_CHECK_SIGNAL"


def without_landing(environ):
    return {key: value for key, value in environ.items() if key not in (LANDING_STATE, LANDING_SIGNAL)}


def tests_env(checkout, environ=None):
    """The environment for the tests of the checkout, beside the marks already there."""
    env = without_landing(os.environ if environ is None else environ)
    roots = [root for root in env.get(TESTS_OF, "").split("\n") if root]
    env[TESTS_OF] = "\n".join(dict.fromkeys([*roots, os.path.realpath(checkout)]))
    return env


def refused_under_tests(checkout, tool, lock):
    """What `tool` says instead of running on the checkout under the mark of its tests, whether or
    not `lock` is held now; None where the checkout has no mark."""
    root = os.path.realpath(checkout)
    if root not in os.environ.get(TESTS_OF, "").split("\n"):
        return None
    return ("%s: refused: this process runs under the tests of %s, and %s takes %s of that worktree, which `make check` "
            "holds while tests run, so a test that starts it waits until its time limit. Build in a directory of the "
            "test's own, or run it on another root (%s is set)." % (tool, root, tool, lock, TESTS_OF))


def may_read_transcripts(role):
    # The reviewer can see holdout source in the item diff.
    return role in {"", "console", "probe-author", "reviewer"}


def transcript_roots():
    home = os.path.expanduser("~")
    claude = [os.path.join(home, ".claude"), os.environ.get("CLAUDE_CONFIG_DIR")]
    codex = [os.path.join(home, ".codex"), os.environ.get("CODEX_HOME")]
    roots = {os.path.abspath(os.path.expanduser(os.path.join(base, leaf)))
             for bases, leaves in ((claude, ("projects",)), (codex, ("sessions", "archived_sessions")))
             for base in bases if base for leaf in leaves}
    return sorted(roots | {os.path.realpath(root) for root in roots})


def module_cache(checkout):
    return os.path.join(os.path.realpath(checkout), ".build", "clang-module-cache")


def checkout_env(checkout, environ=None):
    return dict(without_landing(os.environ if environ is None else environ),
                CLANG_MODULE_CACHE_PATH=module_cache(checkout))


if __name__ == "__main__":
    print(module_cache(sys.argv[1]))
