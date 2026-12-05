// SPDX-License-Identifier: Apache-2.0
// K9: NSArray(array:) with a Swift [Int] of three: the count and the elements.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k9_array_swift_int_other(_ r: Recorder) {
    let s: [Int] = [9, 8, 7]
    let a = NSArray(array: s)
    r.record("count", a.count)
    r.record("values", ints(a))
}
