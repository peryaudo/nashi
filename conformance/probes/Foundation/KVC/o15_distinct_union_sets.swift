// SPDX-License-Identifier: Apache-2.0
// O15: @distinctUnionOfSets.name over a set of two sets.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    @objc var name: String?
    init(_ n: Int?, _ name: String? = nil) {
        self.n = n.map { NSNumber(value: $0) }
        self.name = name
    }
}

func probe_Foundation_KVC_o15_distinct_union_sets(_ r: Recorder) {
    let s = NSSet(array: [NSSet(array: [Item(1, "a"), Item(2, "b")]), NSSet(array: [Item(3, "b"), Item(4, "c")])])
    let v = s.value(forKeyPath: "@distinctUnionOfSets.name")
    r.record("is_set", v is NSSet)
    r.record("is_array", v is NSArray)
    r.record("sorted", (v as? NSSet)?.allObjects.compactMap { $0 as? String }.sorted())
}
