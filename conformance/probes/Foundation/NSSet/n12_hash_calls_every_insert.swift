// SPDX-License-Identifier: Apache-2.0
// N12: the `hash` calls of every member after each of 45 one-by-one additions of distinct members.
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

func probe_Foundation_NSSet_n12_hash_calls_every_insert(_ r: Recorder) {
    let members = (0..<45).map { Counter($0 * 1000 + 1) }
    let m = NSMutableSet()
    for (i, b) in members.enumerated() {
        m.add(b)
        let n = i + 1
        let key = n < 10 ? "0\(n)" : "\(n)"
        r.record("count_after_\(key)", m.count)
        r.record("calls_of_members_after_\(key)", members[0..<n].map { $0.hashCalls })
    }
}
