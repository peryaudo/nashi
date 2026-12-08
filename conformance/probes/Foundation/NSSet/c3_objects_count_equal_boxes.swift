// SPDX-License-Identifier: Apache-2.0
// C3: init(objects:count:) with two equal instances of the probe's class: count and which of the two the set holds.
import Foundation
import ProbeKit

/// A member that compares and hashes one integer (or a hash it is given) and counts the calls it gets.
private final class Box: NSObject {
    var v: Int
    let fixedHash: Int?
    var hashCalls = 0
    var equalCalls = 0
    init(_ v: Int, hash: Int? = nil) {
        self.v = v
        self.fixedHash = hash
        super.init()
    }
    override var hash: Int {
        hashCalls += 1
        return fixedHash ?? v
    }
    override func isEqual(_ object: Any?) -> Bool {
        equalCalls += 1
        guard let o = object as? Box else { return false }
        return o.v == v
    }
}

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c3_objects_count_equal_boxes(_ r: Recorder) {
    let first = Box(1)
    let second = Box(1)
    let s = ([first, second] as [AnyObject]).withUnsafeBufferPointer { NSSet(objects: $0.baseAddress!, count: $0.count) }
    r.record("count", s.count)
    r.record("holds_first", same(s.anyObject(), first))
    r.record("holds_second", same(s.anyObject(), second))
}
