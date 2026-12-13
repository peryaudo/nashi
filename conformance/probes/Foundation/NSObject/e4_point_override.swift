// SPDX-License-Identifier: Apache-2.0
// E4: a subclass that overrides isEqual and hash drives ==, hashValue, Set and Dictionary.
import Foundation
import ProbeKit

private final class Point: NSObject {
    let x: Int
    let y: Int
    init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
    override func isEqual(_ object: Any?) -> Bool {
        guard let o = object as? Point else { return false }
        return o.x == x && o.y == y
    }
    override var hash: Int { x &* 31 &+ y }
}

func probe_Foundation_NSObject_e4_point_override(_ r: Recorder) {
    let p1 = Point(1, 2)
    let p2 = Point(1, 2)
    let p3 = Point(2, 1)
    r.record("p1_eq_p2", p1 == p2)
    r.record("p1_eq_p3", p1 == p3)
    r.record("hashValue_is_hash", p1.hashValue == p1.hash)
    r.record("hash_value", p1.hash)
    r.record("set_count", Set([p1, p2, p3]).count)
    r.record("dict_lookup", [p1: "a"][p2])
    r.record("isEqual", p1.isEqual(p2))
    r.record("as_nsobject", (p1 as NSObject) == p2)
}
