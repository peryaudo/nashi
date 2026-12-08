// SPDX-License-Identifier: Apache-2.0
// C3: init(array:copyItems:) true with one instance twice: copy calls.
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

func probe_Foundation_NSOrderedSet_c3_array_copyitems_dup_instance(_ r: Recorder) {
    let a = Item(1)
    let s = NSOrderedSet(array: [a, a], copyItems: true)
    r.record("count", s.count)
    r.record("copies", a.copies)
}
