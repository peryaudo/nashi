// SPDX-License-Identifier: Apache-2.0
// O23: @distinctUnionOfObjects.name with a nil leaf.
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

func probe_Foundation_KVC_o23_distinct_union_nil(_ r: Recorder) {
    let a = NSArray(array: [Item(1, "a"), Item(2, nil), Item(3, "a")])
    let v = a.value(forKeyPath: "@distinctUnionOfObjects.name")
    r.record("is_array", v is NSArray)
    r.record("count", (v as? NSArray)?.count)
    r.record("strings", (v as? NSArray)?.compactMap { $0 as? String }.sorted())
}
