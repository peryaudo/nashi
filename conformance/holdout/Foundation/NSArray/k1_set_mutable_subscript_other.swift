// SPDX-License-Identifier: Apache-2.0
// K1: assigning m[2] = x on an NSMutableArray: the contents afterwards.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_k1_set_mutable_subscript_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r"])
    m[2] = "z"
    r.record("contents", texts(m))
}
