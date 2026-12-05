// SPDX-License-Identifier: Apache-2.0
// I4: indexOfObjectIdentical(to:in:) on x1, x2, x1: x1 in (1, 2), x2 in (0, 1), x1 in (0, 0).
import Foundation
import ProbeKit

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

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

func probe_Foundation_NSArray_i4_identical_in_range(_ r: Recorder) {
    let x1 = Box(1)
    let x2 = Box(1)
    let a = NSArray(array: [x1, x2, x1])
    r.record("x1_1_2", found(a.indexOfObjectIdentical(to: x1, in: NSRange(location: 1, length: 2))))
    r.record("x2_0_1", found(a.indexOfObjectIdentical(to: x2, in: NSRange(location: 0, length: 1))))
    r.record("x1_0_0", found(a.indexOfObjectIdentical(to: x1, in: NSRange(location: 0, length: 0))))
}
