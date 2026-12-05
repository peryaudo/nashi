// SPDX-License-Identifier: Apache-2.0
// W3: subarray(with:) on an NSMutableArray receiver: the result's contents after the receiver is emptied.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w3_subarray_mutable_receiver(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    let x = m.subarray(with: NSRange(location: 0, length: 2))
    m.removeAllObjects()
    r.record("result", textsOf(x))
}
