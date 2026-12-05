// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) four times onto one element: the contents in order.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m1_add_three_other(_ r: Recorder) {
    let m = mstrs(["p"])
    m.add("q")
    m.add("r")
    m.add("s")
    m.add("t")
    r.record("contents", texts(m))
}
