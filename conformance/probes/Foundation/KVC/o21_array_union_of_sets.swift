// SPDX-License-Identifier: Apache-2.0
// O21: @unionOfSets.tags on an NSArray whose elements expose NSSet values.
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

func probe_Foundation_KVC_o21_array_union_of_sets(_ r: Recorder) {
    let a = NSArray(array: [Item(1, tags: ["a", "b"]), Item(2, tags: ["b", "c"])])
    let v = a.value(forKeyPath: "@distinctUnionOfSets.tags")
    r.record("is_array", v is NSArray)
    r.record("is_set", v is NSSet)
    let items: [Any] = (v as? NSArray).map { $0.map { $0 } } ?? (v as? NSSet)?.allObjects ?? []
    r.record("sorted", items.compactMap { $0 as? String }.sorted())
}
