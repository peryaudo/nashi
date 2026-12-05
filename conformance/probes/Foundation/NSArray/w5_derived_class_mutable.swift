// SPDX-License-Identifier: Apache-2.0
// W5: whether the arrays answered by adding(_:), subarray(with:), objects(at:) and sortedArray(comparator:) on an mutable receiver are NSMutableArray.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

func probe_Foundation_NSArray_w5_derived_class_mutable(_ r: Recorder) {
    let a: NSArray = mstrs(["b", "a"])
    r.record("adding", isMutable(a.adding("c") as NSArray))
    r.record("subarray", isMutable(a.subarray(with: NSRange(location: 0, length: 1)) as NSArray))
    r.record("objects_at", isMutable(a.objects(at: IndexSet([0])) as NSArray))
    r.record("sorted", isMutable(a.sortedArray(comparator: { x, y in (x as! String).compare(y as! String) }) as NSArray))
}
