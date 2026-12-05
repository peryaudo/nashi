// SPDX-License-Identifier: Apache-2.0
// M25: m[3] = "x" on three elements, the index equal to the count: contents and count. May end the process.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m25_subscript_set_at_count(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m[3] = "x"
    r.record("contents", texts(m))
    r.record("count", m.count)
}
