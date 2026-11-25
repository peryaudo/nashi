// SPDX-License-Identifier: Apache-2.0
// Acceptance test 4 (PROMPT.md §9.1 M2, §6.1): on Nashi's target `canImport(UIKit)` is true, so
// the first branch is the one compiled, the import resolves, and the other stops the build.
#if canImport(UIKit)
import UIKit
let uiKitConditionBranch = "canImport(UIKit)"
#else
#error("canImport(UIKit) is false for this target")
#endif
