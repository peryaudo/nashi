// SPDX-License-Identifier: Apache-2.0
// G7: isEqual(to:) on [Box 1, Box 2] and [Box 9, Box 2]: the result and the calls each element got (whether the walk stops at the first difference).
import Foundation
import ProbeKit

/// An object of the probe's own: equal to another Box with the same v, whatever its tag; it counts the isEqual(_:) calls it receives.
private final class Box: NSObject {
    let v: Int
    let tag: Int
    var eqCalls = 0
    init(_ v: Int, tag: Int = 0) {
        self.v = v
        self.tag = tag
    }
    override func isEqual(_ object: Any?) -> Bool {
        eqCalls += 1
        guard let other = object as? Box else { return false }
        return other.v == v
    }
    override var hash: Int { v }
}

func probe_Foundation_NSArray_g7_isEqualToArray_first_differs(_ r: Recorder) {
    let mine = [Box(1), Box(2)]
    let theirs = [Box(9), Box(2)]
    let a = NSArray(array: mine)
    let b = NSArray(array: theirs)
    r.record("result", a.isEqual(to: Array(b)))
    r.record("receiver_calls", mine.map { $0.eqCalls })
    r.record("argument_calls", theirs.map { $0.eqCalls })
}
