// SPDX-License-Identifier: Apache-2.0
// M21: replaceObjects(in: (1, 2), withObjectsFrom: p, q, r, s, range: (0, 1)) on a, b, c, d.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m21_replace_ranges_1_2_0_1(_ r: Recorder) {
    let m = mstrs(["a", "b", "c", "d"])
    m.replaceObjects(in: NSRange(location: 1, length: 2), withObjectsFrom: ["p", "q", "r", "s"], range: NSRange(location: 0, length: 1))
    r.record("contents", texts(m))
}
