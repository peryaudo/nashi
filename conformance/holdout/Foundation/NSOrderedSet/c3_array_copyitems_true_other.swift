// SPDX-License-Identifier: Apache-2.0
// C3: init(array:copyItems:) with true on three items.
import Foundation
import ProbeKit

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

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

func probe_Foundation_NSOrderedSet_c3_array_copyitems_true_other(_ r: Recorder) {
    let a = Item(5), b = Item(6), c = Item(7)
    let s = NSOrderedSet(array: [a, b, c], copyItems: true)
    r.record("copies", [a.copies, b.copies, c.copies])
    r.record("same_as_original", [same(s.object(at: 0), a), same(s.object(at: 1), b), same(s.object(at: 2), c)])
}
