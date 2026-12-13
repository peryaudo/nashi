// SPDX-License-Identifier: Apache-2.0
// E4: as e4_point_override, with a pair class that hashes the sum.
import Foundation
import ProbeKit

private final class Pair: NSObject {
    let a: Int
    let b: Int
    init(_ a: Int, _ b: Int) { self.a = a; self.b = b }
    override func isEqual(_ object: Any?) -> Bool {
        guard let o = object as? Pair else { return false }
        return o.a == a && o.b == b
    }
    override var hash: Int { a &+ b }
}

func probe_Foundation_NSObject_e4_point_override_other(_ r: Recorder) {
    let p = Pair(3, 4)
    let q = Pair(3, 4)
    let s = Pair(4, 3)
    r.record("p_eq_q", p == q)
    r.record("p_eq_s", p == s)
    r.record("same_hash", p.hashValue == s.hashValue)
    r.record("set_count", Set([p, q, s]).count)
    r.record("dict_lookup", [p: 1][q])
    r.record("dict_lookup_other", [p: 1][s])
}
