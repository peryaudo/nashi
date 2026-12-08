// SPDX-License-Identifier: Apache-2.0
// M12: a member whose integer is changed from 10 to 20 after insertion among others: count and three lookups.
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

func probe_Foundation_NSSet_m12_member_hash_changed_other(_ r: Recorder) {
    let b = Box(10)
    let m = NSMutableSet()
    m.add(Box(30))
    m.add(b)
    b.v = 20
    r.record("count", m.count)
    r.record("contains_changed_object", m.contains(b))
    r.record("contains_old_value", m.contains(Box(10)))
    r.record("contains_new_value", m.contains(Box(20)))
}
