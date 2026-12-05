// SPDX-License-Identifier: Apache-2.0
// K9: NSArray(array:) with an NSArray: the count and the elements.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k9_array_nsarray(_ r: Recorder) {
    let n = nums([4, 5])
    let a = NSArray(array: n)
    r.record("count", a.count)
    r.record("values", ints(a))
}
