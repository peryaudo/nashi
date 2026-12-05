// SPDX-License-Identifier: Apache-2.0
// W1: adding("z") on p, q, r: the result and the receiver's count afterwards.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w1_adding_other(_ r: Recorder) {
    let a = strs(["p", "q", "r"])
    let x = a.adding("z")
    r.record("result", textsOf(x))
    r.record("receiver_count", a.count)
}
