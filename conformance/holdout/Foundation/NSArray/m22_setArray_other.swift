// SPDX-License-Identifier: Apache-2.0
// M22: setArray([p]) on a, b, c: the contents and whether still the same object.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m22_setArray_other(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    let before = m
    m.setArray(["p"])
    r.record("contents", texts(m))
    r.record("same_array", before === m)
}
