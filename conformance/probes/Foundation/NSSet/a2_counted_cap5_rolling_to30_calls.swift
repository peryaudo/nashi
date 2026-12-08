// SPDX-License-Identifier: Apache-2.0
// A2: how many hash and isEqual: calls the members get while a counted set of capacity 5 goes
// through the rolling sequence (add 1 to 5, then remove the oldest and add the next, up to 30).
import Foundation
import ProbeKit

private final class Counter: NSObject {
    nonisolated(unsafe) static var hashCalls = 0
    nonisolated(unsafe) static var equalCalls = 0
    let v: Int
    init(_ v: Int) {
        self.v = v
        super.init()
    }
    override var hash: Int {
        Counter.hashCalls += 1
        return v
    }
    override func isEqual(_ object: Any?) -> Bool {
        Counter.equalCalls += 1
        guard let o = object as? Counter else { return false }
        return o.v == v
    }
}

func probe_Foundation_NSSet_a2_counted_cap5_rolling_to30_calls(_ r: Recorder) {
    Counter.hashCalls = 0
    Counter.equalCalls = 0
    let members = (1...30).map { Counter($0) }
    let s = NSCountedSet(capacity: 5)
    for i in 0..<5 { s.add(members[i]) }
    for i in 5..<30 {
        s.remove(members[i - 5])
        s.add(members[i])
    }
    r.record("count", s.count)
    r.record("hash_calls", Counter.hashCalls)
    r.record("isequal_calls", Counter.equalCalls)
}
