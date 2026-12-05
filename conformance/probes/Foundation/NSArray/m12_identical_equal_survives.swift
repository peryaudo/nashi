// SPDX-License-Identifier: Apache-2.0
// M12: after removeObject(identicalTo: x1) on x1, x2, x1, index(of: x1) by equality: the equal and distinct x2 that survived.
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

func probe_Foundation_NSArray_m12_identical_equal_survives(_ r: Recorder) {
    let x1 = Box(1)
    let x2 = Box(1)
    let m = NSMutableArray(array: [x1, x2, x1])
    m.removeObject(identicalTo: x1)
    let i = m.index(of: x1)
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
