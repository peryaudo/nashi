// SPDX-License-Identifier: Apache-2.0
// M20: replaceObjects(in: (1, 2), withObjectsFrom: [x, y, z]) on a, b, c, d.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m20_replace_range_1_2_xyz(_ r: Recorder) {
    let m = mstrs(["a", "b", "c", "d"])
    m.replaceObjects(in: NSRange(location: 1, length: 2), withObjectsFrom: ["x", "y", "z"] as [Any])
    r.record("contents", texts(m))
}
