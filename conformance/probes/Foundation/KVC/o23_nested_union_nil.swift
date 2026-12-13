// SPDX-License-Identifier: Apache-2.0
// O23: @distinctUnionOfArrays.tags where one element has an empty list.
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

func probe_Foundation_KVC_o23_nested_union_nil(_ r: Recorder) {
    let a = NSArray(array: [Item(1, tags: ["a"]), Item(2, tags: []), Item(3, tags: ["a", "b"])])
    let v = a.value(forKeyPath: "@distinctUnionOfArrays.tags")
    r.record("is_array", v is NSArray)
    r.record("sorted", (v as? NSArray)?.compactMap { $0 as? String }.sorted())
}
