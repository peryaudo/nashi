// SPDX-License-Identifier: Apache-2.0
// Acceptance test 4 (PROMPT.md §9.1 M2, §6.1): on Nashi's target `#if os(iOS)` is true, so the
// first branch is the one compiled and the other stops the build.
#if os(iOS)
let osConditionBranch = "os(iOS)"
#else
#error("os(iOS) is false for this target")
#endif
