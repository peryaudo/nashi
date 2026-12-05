// SPDX-License-Identifier: Apache-2.0
// M21: replaceObjects(in: (2, 1), withObjectsFrom: w, x, y, z, range: (0, 3)) on a, b, c.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m21_replace_ranges_1_1_1_2_other(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.replaceObjects(in: NSRange(location: 2, length: 1), withObjectsFrom: ["w", "x", "y", "z"], range: NSRange(location: 0, length: 3))
    r.record("contents", texts(m))
}
