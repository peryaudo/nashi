// SPDX-License-Identifier: Apache-2.0
// B1: [-4, 0, 99, 7] as NSArray: count, whether each element is NSNumber, intValues.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_b1_ints_other(_ r: Recorder) {
    let a = [-4, 0, 99, 7] as NSArray
    r.record("count", a.count)
    r.record("is_number", (0..<a.count).map { a.object(at: $0) is NSNumber })
    r.record("values", ints(a))
}
