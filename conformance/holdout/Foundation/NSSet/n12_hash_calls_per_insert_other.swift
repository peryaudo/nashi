// SPDX-License-Identifier: Apache-2.0
// N12: how often a member gets `hash` while 2, 7 and 20 distinct members are added one by one.
import Foundation
import ProbeKit

/// A member of its own integer that counts the `hash` calls it gets.
private final class Counter: NSObject {
    let v: Int
    var hashCalls = 0
    init(_ v: Int) {
        self.v = v
        super.init()
    }
    override var hash: Int {
        hashCalls += 1
        return v
    }
    override func isEqual(_ object: Any?) -> Bool {
        guard let o = object as? Counter else { return false }
        return o.v == v
    }
}

func probe_Foundation_NSSet_n12_hash_calls_per_insert_other(_ r: Recorder) {
    let members = (0..<20).map { Counter($0 * 77 + 5) }
    let m = NSMutableSet()
    for (i, b) in members.enumerated() {
        m.add(b)
        let n = i + 1
        if n == 2 || n == 7 || n == 20 {
            r.record("count_\(n)", m.count)
            r.record("first_hash_calls_\(n)", members[0].hashCalls)
            r.record("last_hash_calls_\(n)", b.hashCalls)
            r.record("total_hash_calls_\(n)", members[0..<n].reduce(0) { $0 + $1.hashCalls })
        }
    }
}
