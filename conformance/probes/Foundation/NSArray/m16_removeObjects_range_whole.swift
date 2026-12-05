// SPDX-License-Identifier: Apache-2.0
// M16: removeObjects(in: (0, 4)) on a, b, c, d.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m16_removeObjects_range_whole(_ r: Recorder) {
    let m = mstrs(["a", "b", "c", "d"])
    m.removeObjects(in: NSRange(location: 0, length: 4))
    r.record("contents", texts(m))
}
