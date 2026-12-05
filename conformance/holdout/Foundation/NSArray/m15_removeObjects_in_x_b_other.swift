// SPDX-License-Identifier: Apache-2.0
// M15: removeObjects(in: [q, z, r]) on p, q, r, q.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m15_removeObjects_in_x_b_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r", "q"])
    m.removeObjects(in: ["q", "z", "r"] as [Any])
    r.record("contents", texts(m))
}
