// SPDX-License-Identifier: Apache-2.0
// L4: contains with the very object that is the member: hash and isEqual calls.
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

func probe_Foundation_NSSet_l4_identical_argument_counts(_ r: Recorder) {
    let m = Box(1)
    let s = NSSet(array: [m])
    m.hashCalls = 0
    m.equalCalls = 0
    let found = s.contains(m)
    r.record("contains", found)
    r.record("hash_calls", m.hashCalls)
    r.record("equal_calls", m.equalCalls)
}
