// SPDX-License-Identifier: Apache-2.0
// O15: @unionOfSets.name on an NSArray of two sets (NSOrderedSet does not implement it).
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var name: String?
    init(_ n: Int, _ name: String? = nil) {
        self.name = name
    }
}

func probe_Foundation_KVC_o15_union_sets_orderedset(_ r: Recorder) {
    let s = NSArray(array: [NSSet(array: [Item(1, "a"), Item(2, "b")]), NSSet(array: [Item(3, "b"), Item(4, "c")])])
    let v = s.value(forKeyPath: "@unionOfSets.name")
    r.record("is_set", v is NSSet)
    r.record("is_array", v is NSArray)
    let items: [Any] = (v as? NSSet)?.allObjects ?? (v as? NSArray).map { $0.map { $0 } } ?? []
    r.record("sorted", items.compactMap { $0 as? String }.sorted())
}
