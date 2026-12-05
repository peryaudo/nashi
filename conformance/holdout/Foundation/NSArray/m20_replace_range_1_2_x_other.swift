// SPDX-License-Identifier: Apache-2.0
// M20: replaceObjects(in: (1, 3), withObjectsFrom: z) on p, q, r, s, t.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m20_replace_range_1_2_x_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r", "s", "t"])
    m.replaceObjects(in: NSRange(location: 1, length: 3), withObjectsFrom: ["z"])
    r.record("contents", texts(m))
}
