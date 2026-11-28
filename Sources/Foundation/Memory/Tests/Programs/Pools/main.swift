// SPDX-License-Identifier: Apache-2.0
// The program Pools: NSAutoreleasePool is used by the Objective-C half alone (manual.m).
// Without an argument it prints one line for every check that fails and, last, the number of
// checks made, which the test states. With an argument it reaches the member the argument
// names (FMReach) and must not come back.

import Foundation

if CommandLine.arguments.count > 1 {
    FMReach(CommandLine.arguments[1])
}
print("checks:", FMPoolChecks())
