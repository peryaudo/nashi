// SPDX-License-Identifier: Apache-2.0
// M25: m[1] = "x" on a, b, c, then reading m[1].
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m25_subscript_set(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m[1] = "x"
    r.record("contents", texts(m))
    r.record("read", text(m[1]))
}
