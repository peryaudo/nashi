// SPDX-License-Identifier: Apache-2.0
// O15: @unionOfArrays.name over two arrays.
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

func probe_Foundation_KVC_o15_union_arrays(_ r: Recorder) {
    let a1 = NSArray(array: [Item(1, "a"), Item(2, "b")])
    let a2 = NSArray(array: [Item(3, "b"), Item(4, "c")])
    let v = NSArray(array: [a1, a2]).value(forKeyPath: "@unionOfArrays.name")
    r.record("is_array", v is NSArray)
    r.record("names", (v as? NSArray)?.compactMap { $0 as? String })
}
