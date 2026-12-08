// SPDX-License-Identifier: Apache-2.0
// C6: init(set:copyItems:) true with two items: copy calls.
import Foundation
import ProbeKit

/// A member class that copies, equal when its integer is equal.
private final class Item: NSObject, NSCopying {
    let v: Int
    var copies = 0
    init(_ v: Int) { self.v = v }
    override func isEqual(_ object: Any?) -> Bool { (object as? Item)?.v == v }
    override var hash: Int { v }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return Item(v)
    }
}

func probe_Foundation_NSOrderedSet_c6_set_copyitems_true(_ r: Recorder) {
    let a = Item(1), b = Item(2)
    let s = NSOrderedSet(set: Set<AnyHashable>([a, b]), copyItems: true)
    r.record("count", s.count)
    r.record("copies", [a.copies, b.copies])
}
