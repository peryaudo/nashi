// SPDX-License-Identifier: Apache-2.0
// M17: replaceObject(at: 3, with: "z") on p, q, r, s: the contents and count.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m17_replace_at_2_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r", "s"])
    m.replaceObject(at: 3, with: "z")
    r.record("contents", texts(m))
    r.record("count", m.count)
}
