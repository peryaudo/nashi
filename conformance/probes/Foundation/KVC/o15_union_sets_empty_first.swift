// SPDX-License-Identifier: Apache-2.0
// O15: @unionOfSets.name with the empty inner set first and last.
import Foundation
import ProbeKit


private final class Item: NSObject {
    @objc var name: String?
    init(_ name: String) { self.name = name }
}

func probe_Foundation_KVC_o15_union_sets_empty_first(_ r: Recorder) {
    let a = NSArray(array: [NSSet(), NSSet(array: [Item("a"), Item("a")]), NSSet(array: [Item("b")])])
    let v = a.value(forKeyPath: "@unionOfSets.name")
    r.record("empty_first", ((v as? NSArray)?.compactMap { $0 as? String } ?? []).sorted())
    let b = NSArray(array: [NSSet(array: [Item("a"), Item("a")]), NSSet(array: [Item("b")]), NSSet()])
    let w = b.value(forKeyPath: "@unionOfSets.name")
    r.record("empty_last", ((w as? NSArray)?.compactMap { $0 as? String } ?? []).sorted())
}
