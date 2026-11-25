// SPDX-License-Identifier: Apache-2.0
// Acceptance test 2 (PROMPT.md §9.1 M2): Swift calls a class written in Objective-C, and that
// class calls a Swift class.
import Foundation

let counter = NAObjCCounter(start: 20)
counter.add(1)
print("Objective-C called from Swift, total:", counter.total)
print("Swift called from Objective-C, doubled:", counter.totalDoubledBySwift())
