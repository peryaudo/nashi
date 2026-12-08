// SPDX-License-Identifier: Apache-2.0
// C3: init(array:copyItems:) with false: copy(with:) calls and identity.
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

func probe_Foundation_NSOrderedSet_c3_array_copyitems_false(_ r: Recorder) {
    let a = Item(1), b = Item(2)
    let s = NSOrderedSet(array: [a, b], copyItems: false)
    r.record("copies", [a.copies, b.copies])
    r.record("same_as_original", [same(s.object(at: 0), a), same(s.object(at: 1), b)])
}
