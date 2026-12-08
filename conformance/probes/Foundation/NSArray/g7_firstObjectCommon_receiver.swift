// SPDX-License-Identifier: Apache-2.0
// G7: firstObjectCommon(with:) of [Box 1, Box 2] and [Box 2 (tag 5)]: the tag of the result and the isEqual(_:) calls each element got.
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

func probe_Foundation_NSArray_g7_firstObjectCommon_receiver(_ r: Recorder) {
    let mine = [Box(1, tag: 1), Box(2, tag: 2)]
    let theirs = [Box(2, tag: 5)]
    let a = NSArray(array: mine)
    let b = NSArray(array: theirs)
    let c = a.firstObjectCommon(with: Array(b)) as? Box
    r.record("tag", c?.tag)
    r.record("receiver_calls", mine.map { $0.eqCalls })
    r.record("argument_calls", theirs.map { $0.eqCalls })
}
