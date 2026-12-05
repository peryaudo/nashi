// SPDX-License-Identifier: Apache-2.0
// W5: the arrays a Swift caller receives from adding(_:), subarray(with:), objects(at:) and sortedArray(comparator:) on a mutable receiver, as NSArray: isKind(of: NSMutableArray.self) and whether copy() answers the very array.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

/// Whether copy() of an object answers that very object, the reading by which an immutable array differs from a mutable one (Q6); both stay alive until compared.
private func copyIsSelf(_ x: Any?) -> Bool {
    guard let o = x as? NSObject else { return false }
    let c = o.copy() as AnyObject
    return c === o
}

func probe_Foundation_NSArray_w5_derived_class_mutable(_ r: Recorder) {
    let a: NSArray = mstrs(["b", "a"])
    let added = a.adding("c") as NSArray
    let sub = a.subarray(with: NSRange(location: 0, length: 1)) as NSArray
    let picked = a.objects(at: IndexSet([0])) as NSArray
    let sorted = a.sortedArray(comparator: { x, y in (x as! String).compare(y as! String) }) as NSArray
    r.record("adding", isMutable(added))
    r.record("subarray", isMutable(sub))
    r.record("objects_at", isMutable(picked))
    r.record("sorted", isMutable(sorted))
    r.record("adding_copy_is_self", copyIsSelf(added))
    r.record("subarray_copy_is_self", copyIsSelf(sub))
    r.record("objects_at_copy_is_self", copyIsSelf(picked))
    r.record("sorted_copy_is_self", copyIsSelf(sorted))
}
