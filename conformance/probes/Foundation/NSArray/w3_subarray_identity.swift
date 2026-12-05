// SPDX-License-Identifier: Apache-2.0
// W3: subarray(with:) on boxes: whether the elements are the very boxes.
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

func probe_Foundation_NSArray_w3_subarray_identity(_ r: Recorder) {
    let boxes = [Box(1), Box(2), Box(3)]
    let x = NSArray(array: boxes).subarray(with: NSRange(location: 1, length: 2))
    r.record("identical", allSameOf(x, [boxes[1], boxes[2]]))
}
