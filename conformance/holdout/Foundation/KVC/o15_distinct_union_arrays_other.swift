// SPDX-License-Identifier: Apache-2.0
// O15: distinct union of two arrays with no overlap.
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

func probe_Foundation_KVC_o15_distinct_union_arrays_other(_ r: Recorder) {
    let a1 = NSArray(array: [Item(1, "p")])
    let a2 = NSArray(array: [Item(2, "q")])
    let v = NSArray(array: [a1, a2]).value(forKeyPath: "@distinctUnionOfArrays.name")
    r.record("sorted", (v as? NSArray)?.compactMap { $0 as? String }.sorted())
}
