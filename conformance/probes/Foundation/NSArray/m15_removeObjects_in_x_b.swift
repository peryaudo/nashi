// SPDX-License-Identifier: Apache-2.0
// M15: removeObjects(in: [x, b]) on a, b, c, a, d.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m15_removeObjects_in_x_b(_ r: Recorder) {
    let m = mstrs(["a", "b", "c", "a", "d"])
    m.removeObjects(in: ["x", "b"] as [Any])
    r.record("contents", texts(m))
}
