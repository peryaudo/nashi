// SPDX-License-Identifier: Apache-2.0
// L4: contains with an unequal instance whose hash is the same: the answer and the four counts.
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

func probe_Foundation_NSSet_l4_colliding_argument_counts(_ r: Recorder) {
    let m = Box(1)
    let s = NSSet(array: [m])
    m.hashCalls = 0
    m.equalCalls = 0
    let a = Box(2, hash: 1)
    let found = s.contains(a)
    r.record("contains", found)
    r.record("member_hash", m.hashCalls)
    r.record("member_equal", m.equalCalls)
    r.record("argument_hash", a.hashCalls)
    r.record("argument_equal", a.equalCalls)
}
