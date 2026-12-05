// SPDX-License-Identifier: Apache-2.0
// W1: adding(_:) on an NSMutableArray receiver: the result, and its count after the receiver grows.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w1_adding_mutable_receiver(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    let x = m.adding("c")
    m.add("d")
    r.record("result", textsOf(x))
    r.record("count_after", x.count)
}
