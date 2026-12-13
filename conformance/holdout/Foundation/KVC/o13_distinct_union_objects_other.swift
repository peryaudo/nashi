// SPDX-License-Identifier: Apache-2.0
// O13: distinct form of another list.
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

func probe_Foundation_KVC_o13_distinct_union_objects_other(_ r: Recorder) {
    let a = NSArray(array: [Item(1, "z"), Item(2, "z"), Item(3, "y")])
    let names = (a.value(forKeyPath: "@distinctUnionOfObjects.name") as? NSArray)?.compactMap { $0 as? String }
    r.record("sorted", names?.sorted())
    r.record("count", names?.count)
}
