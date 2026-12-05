// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) on one box with three boxes: whether the result's elements are the very boxes of both sources.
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

/// Whether the elements of a Swift array of Any are, in order, the very objects given.
private func allSameOf(_ a: [Any], _ objects: [AnyObject]) -> [Bool] {
    a.indices.map { $0 < objects.count && (a[$0] as AnyObject) === objects[$0] }
}

func probe_Foundation_NSArray_w2_addingObjects_identity_other(_ r: Recorder) {
    let first = [Box(9)]
    let second = [Box(1), Box(2), Box(3)]
    let x = NSArray(array: first).addingObjects(from: second)
    r.record("identical", allSameOf(x, first + second))
}
