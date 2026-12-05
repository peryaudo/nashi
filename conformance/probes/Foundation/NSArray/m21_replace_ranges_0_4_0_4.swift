// SPDX-License-Identifier: Apache-2.0
// M21: replaceObjects(in: (0, 4), withObjectsFrom: p, q, r, s, range: (0, 4)) on a, b, c, d.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m21_replace_ranges_0_4_0_4(_ r: Recorder) {
    let m = mstrs(["a", "b", "c", "d"])
    m.replaceObjects(in: NSRange(location: 0, length: 4), withObjectsFrom: ["p", "q", "r", "s"], range: NSRange(location: 0, length: 4))
    r.record("contents", texts(m))
}
