// SPDX-License-Identifier: Apache-2.0
// O15: the class of the distinct union over an NSArray of sets.
import Foundation
import ProbeKit


private final class Item: NSObject {
    @objc var name: String?
    init(_ name: String) { self.name = name }
}

func probe_Foundation_KVC_o15_distinct_union_sets_class(_ r: Recorder) {
    let s = NSArray(array: [NSSet(array: [Item("a"), Item("b")]), NSSet(array: [Item("b")])])
    let v = s.value(forKeyPath: "@distinctUnionOfSets.name")
    r.record("is_array", v is NSArray)
    r.record("is_set", v is NSSet)
    r.record("sorted", ((v as? NSArray)?.compactMap { $0 as? String } ?? (v as? NSSet)?.allObjects.compactMap { $0 as? String } ?? []).sorted())
}
