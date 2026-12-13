// SPDX-License-Identifier: Apache-2.0
// O13: @unionOfObjects.name keeps order and duplicates.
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

func probe_Foundation_KVC_o13_union_objects(_ r: Recorder) {
    let v = NSArray(array: [Item(1, "b"), Item(2, "a"), Item(3, "b"), Item(4, "c")]).value(forKeyPath: "@unionOfObjects.name")
    r.record("is_array", v is NSArray)
    r.record("names", (v as? NSArray)?.compactMap { $0 as? String })
}
