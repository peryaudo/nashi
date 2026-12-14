# SPDX-License-Identifier: Apache-2.0
# Keep implicit Clang modules local because each checkout stages its own compiler resource directory.
import os
import sys


def may_read_transcripts(role):
    # The reviewer can see holdout source in the item diff.
    return role in {"", "supervisor", "probe-author", "reviewer"}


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
    return dict(os.environ if environ is None else environ,
                CLANG_MODULE_CACHE_PATH=module_cache(checkout))


if __name__ == "__main__":
    print(module_cache(sys.argv[1]))
