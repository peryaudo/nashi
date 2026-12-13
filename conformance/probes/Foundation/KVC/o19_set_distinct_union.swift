// SPDX-License-Identifier: Apache-2.0
// O19: @distinctUnionOfObjects.name on an NSSet.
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

func probe_Foundation_KVC_o19_set_distinct_union(_ r: Recorder) {
    let s = NSSet(array: [Item(1, "a"), Item(2, "a"), Item(3, "b")])
    let v = s.value(forKeyPath: "@distinctUnionOfObjects.name")
    r.record("is_set", v is NSSet)
    r.record("is_array", v is NSArray)
    let items: [Any] = (v as? NSSet)?.allObjects ?? (v as? NSArray).map { $0.map { $0 } } ?? []
    r.record("sorted", items.compactMap { $0 as? String }.sorted())
}
