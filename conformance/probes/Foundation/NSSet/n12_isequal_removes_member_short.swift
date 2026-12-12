// SPDX-License-Identifier: Apache-2.0
// N12: the same set and armed member without the last add(_:); disarmed before the records.
import Foundation
import ProbeKit

nonisolated(unsafe) private var holder: NSMutableSet?

/// A member of one hash; the one flagged `remover` acts on the set once when asked `isEqual`.
private final class Box: NSObject {
    let v: Int
    var remover = false
    var victim: Box?
    var equalCalls = 0
    init(_ v: Int) {
        self.v = v
        super.init()
    }
    override var hash: Int { 7 }
    override func isEqual(_ object: Any?) -> Bool {
        equalCalls += 1
        if remover, let victim { remover = false; holder?.remove(victim) }
        guard let o = object as? Box else { return false }
        return o.v == v
    }
}

func probe_Foundation_NSSet_n12_isequal_removes_member_short(_ r: Recorder) {
    let a = Box(1), b = Box(2), c = Box(3)
    let m = NSMutableSet()
    holder = m
    m.add(a)
    m.add(b)
    a.remover = true
    a.victim = b
    a.equalCalls = 0
    a.remover = false
    let callsWithoutAdd = a.equalCalls
    holder = nil
    r.record("count", m.count)
    r.record("contains_a", m.contains(a))
    r.record("contains_b", m.contains(b))
    r.record("contains_c", m.contains(c))
    r.record("a_equal_calls_without_add_positive", callsWithoutAdd > 0)
}
