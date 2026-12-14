# SPDX-License-Identifier: Apache-2.0
# Keep implicit Clang modules local because each checkout stages its own compiler resource directory.
import os
import sys


def module_cache(checkout):
    return os.path.join(os.path.realpath(checkout), ".build", "clang-module-cache")


def checkout_env(checkout, environ=None):
    return dict(os.environ if environ is None else environ,
                CLANG_MODULE_CACHE_PATH=module_cache(checkout))


if __name__ == "__main__":
    print(module_cache(sys.argv[1]))
