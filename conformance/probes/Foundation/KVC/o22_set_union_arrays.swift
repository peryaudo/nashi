// SPDX-License-Identifier: Apache-2.0
// O22: @unionOfArrays.tags on an NSSet.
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

func probe_Foundation_KVC_o22_set_union_arrays(_ r: Recorder) {
    let s = NSSet(array: [Item(1, tags: ["a", "b"]), Item(2, tags: ["b", "c"])])
    let v = s.value(forKeyPath: "@unionOfArrays.tags")
    r.record("is_array", v is NSArray)
    r.record("is_set", v is NSSet)
    let items: [Any] = (v as? NSArray).map { $0.map { $0 } } ?? (v as? NSSet)?.allObjects ?? []
    r.record("sorted", items.compactMap { $0 as? String }.sorted())
}
