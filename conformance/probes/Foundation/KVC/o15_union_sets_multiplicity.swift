// SPDX-License-Identifier: Apache-2.0
// O15: @unionOfSets.name with equal projected values inside one set and an empty inner set.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var name: String?
    init(_ name: String) { self.name = name }
}

func probe_Foundation_KVC_o15_union_sets_multiplicity(_ r: Recorder) {
    let s = NSArray(array: [NSSet(array: [Item("a"), Item("a"), Item("b")]), NSSet(), NSSet(array: [Item("a")])])
    let v = s.value(forKeyPath: "@unionOfSets.name")
    let items: [Any] = (v as? NSSet)?.allObjects ?? (v as? NSArray).map { $0.map { $0 } } ?? []
    r.record("sorted", items.compactMap { $0 as? String }.sorted())
    let d = s.value(forKeyPath: "@distinctUnionOfSets.name")
    let di: [Any] = (d as? NSSet)?.allObjects ?? (d as? NSArray).map { $0.map { $0 } } ?? []
    r.record("distinct_sorted", di.compactMap { $0 as? String }.sorted())
}
