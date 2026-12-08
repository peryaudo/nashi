// SPDX-License-Identifier: Apache-2.0
// C4: init(array:range:copyItems:) with true and the range (1, 2): copy calls.
import Foundation
import ProbeKit

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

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

func probe_Foundation_NSOrderedSet_c4_array_range_with_copy(_ r: Recorder) {
    let items = [Item(1), Item(2), Item(3), Item(4)]
    let s = NSOrderedSet(array: items, range: rng(1, 2), copyItems: true)
    r.record("count", s.count)
    r.record("copies", items.map { $0.copies })
}
