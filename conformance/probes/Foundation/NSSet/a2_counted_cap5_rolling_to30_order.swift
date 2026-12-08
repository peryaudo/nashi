// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a counted set of capacity 5 after adding 1 to 5, then removing the oldest
// member and adding the next number, up to 30.
import Foundation
import ProbeKit

private final class Counter: NSObject {
    let v: Int
    init(_ v: Int) {
        self.v = v
        super.init()
    }
    override var hash: Int { v }
    override func isEqual(_ object: Any?) -> Bool {
        guard let o = object as? Counter else { return false }
        return o.v == v
    }
}

func probe_Foundation_NSSet_a2_counted_cap5_rolling_to30_order(_ r: Recorder) {
    let members = (1...30).map { Counter($0) }
    let s = NSCountedSet(capacity: 5)
    for i in 0..<5 { s.add(members[i]) }
    for i in 5..<30 {
        s.remove(members[i - 5])
        s.add(members[i])
    }
    r.record("count", s.count)
    r.record("order", s.allObjects.map { ($0 as? Counter)?.v ?? -1 })
}
