// SPDX-License-Identifier: Apache-2.0
// I4: indexOfObjectIdentical(to: y3) on y1, y2, y3 equal and distinct, beside index(of: y3).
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

func probe_Foundation_NSArray_i4_identical_second_other(_ r: Recorder) {
    let y1 = Box(5)
    let y2 = Box(5)
    let y3 = Box(5)
    let a = NSArray(array: [y1, y2, y3])
    r.record("identical", found(a.indexOfObjectIdentical(to: y3)))
    r.record("equal", found(a.index(of: y3)))
}
