// SPDX-License-Identifier: Apache-2.0
// O20: @distinctUnionOfObjects.name on an NSOrderedSet.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    @objc var name: String?
    @objc var tags: NSArray = []
    init(_ n: Int?, _ name: String? = nil, tags: [String] = []) {
        self.n = n.map { NSNumber(value: $0) }
        self.name = name
        self.tags = tags as NSArray
    }
}

func probe_Foundation_KVC_o20_ordered_set_distinct_union(_ r: Recorder) {
    let s = NSOrderedSet(array: [Item(1, "a"), Item(2, "a"), Item(3, "b")])
    let v = s.value(forKeyPath: "@distinctUnionOfObjects.name")
    r.record("is_array", v is NSArray)
    r.record("is_set", v is NSSet)
    r.record("is_ordered_set", v is NSOrderedSet)
    let items: [Any] = (v as? NSArray).map { $0.map { $0 } } ?? (v as? NSSet)?.allObjects ?? (v as? NSOrderedSet)?.array ?? []
    r.record("sorted", items.compactMap { $0 as? String }.sorted())
}
