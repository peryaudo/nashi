// SPDX-License-Identifier: Apache-2.0
// M4: insert(x, y, z, at: {3, 4, 5}) on p, q, r: the contents.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m4_insert_set_ab_4_5_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r"])
    m.insert(["x", "y", "z"], at: IndexSet([3, 4, 5]))
    r.record("contents", texts(m))
}
