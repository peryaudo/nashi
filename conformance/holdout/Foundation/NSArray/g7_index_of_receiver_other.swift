// SPDX-License-Identifier: Apache-2.0
// G7: index(of:) with a box of v 30 on boxes 10, 20, 30, 40: the result and the isEqual(_:) calls each object received.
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

func probe_Foundation_NSArray_g7_index_of_receiver_other(_ r: Recorder) {
    let boxes = [Box(10), Box(20), Box(30), Box(40)]
    let a = NSArray(array: boxes)
    let probe = Box(30)
    let i = a.index(of: probe)
    r.record("index", found(i))
    r.record("searched_calls", probe.eqCalls)
    r.record("element_calls", boxes.map { $0.eqCalls })
}
