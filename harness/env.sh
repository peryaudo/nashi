# SPDX-License-Identifier: Apache-2.0
# Sourced by harness and tools scripts. Defines the repository roots and puts the pinned toolchain on PATH.
[ -f "$HOME/.nashi.env" ] && . "$HOME/.nashi.env"
NASHI_WT="$(git rev-parse --show-toplevel)"
NASHI_ROOT="$(cd "$(git rev-parse --git-common-dir)/.." && pwd)"
# Each checkout stages its own compiler resource directory, so its implicit modules stay local.
NASHI_CACHE_CHECKOUT="$(cd "$NASHI_WT" && pwd -P)" || return
CLANG_MODULE_CACHE_PATH="$NASHI_CACHE_CHECKOUT/.build/clang-module-cache"
unset NASHI_CACHE_CHECKOUT
export CLANG_MODULE_CACHE_PATH
NASHI_SWIFT_VERSION="$(cat "$NASHI_WT/toolchain/SWIFT_VERSION")"
NASHI_TOOLCHAIN="${NASHI_TOOLCHAIN_DIR:-$HOME/.local/toolchains}/swift-$NASHI_SWIFT_VERSION-RELEASE-ubuntu24.04-$(uname -m)"
PATH="$NASHI_TOOLCHAIN/usr/bin:$PATH"
NASHI_STATE="$NASHI_ROOT/harness/state"
mkdir -p "$NASHI_STATE"
export NASHI_WT NASHI_ROOT NASHI_SWIFT_VERSION NASHI_TOOLCHAIN NASHI_STATE PATH
# The human allowed uploads to the R2 bucket although its lifecycle rule cannot be read with the
# token (PROMPT.md §7.8).
export NASHI_R2_UPLOAD_ALLOWED="${NASHI_R2_UPLOAD_ALLOWED:-human-2026-11-23}"
