// SPDX-License-Identifier: Apache-2.0
// L5: two instances with the same hash and unequal: count.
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

func probe_Foundation_NSSet_l5_same_hash_unequal(_ r: Recorder) {
    let a = Box(1, hash: 7)
    let b = Box(2, hash: 7)
    let s = NSSet(array: [a, b])
    r.record("count", s.count)
}
