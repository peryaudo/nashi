// SPDX-License-Identifier: Apache-2.0
// O14: @unionOfObjects.name with a nil leaf.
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

func probe_Foundation_KVC_o14_union_nil(_ r: Recorder) {
    let a = NSArray(array: [Item(1, "a"), Item(2, nil), Item(3, "c")])
    let v = a.value(forKeyPath: "@unionOfObjects.name")
    r.record("is_array", v is NSArray)
    r.record("count", (v as? NSArray)?.count)
}
