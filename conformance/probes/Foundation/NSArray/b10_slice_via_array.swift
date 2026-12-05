// SPDX-License-Identifier: Apache-2.0
// B10: Array(slice) as NSArray: the count and elements.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_b10_slice_via_array(_ r: Recorder) {
    let s = [1, 2, 3, 4][1..<3]
    let a = Array(s) as NSArray
    r.record("count", a.count)
    r.record("values", ints(a))
}
