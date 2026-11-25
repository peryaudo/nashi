// SPDX-License-Identifier: Apache-2.0
// Acceptance test 2 (PROMPT.md §9.1 M2): the Swift class that Objective-C calls.
import Foundation

@objc(NASwiftDoubler)
public final class SwiftDoubler: NSObject {
    @objc public func doubled(_ value: Int) -> Int {
        value * 2
    }
}
