// SPDX-License-Identifier: Apache-2.0
// B10: Array(contiguous) as NSArray: the count and elements.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_b10_contiguous_via_array(_ r: Recorder) {
    let c = ContiguousArray([5, 6, 7])
    let a = Array(c) as NSArray
    r.record("count", a.count)
    r.record("values", ints(a))
}
