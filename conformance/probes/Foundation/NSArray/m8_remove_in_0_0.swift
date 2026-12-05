// SPDX-License-Identifier: Apache-2.0
// M8: remove("a", in: (0, 0)) on a, b, a, c, a.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_m8_remove_in_0_0(_ r: Recorder) {
    let m = mstrs(["a", "b", "a", "c", "a"])
    m.remove("a", in: NSRange(location: 0, length: 0))
    r.record("contents", texts(m))
}
