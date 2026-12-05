// SPDX-License-Identifier: Apache-2.0
// V2: value(forKey: "@count") on an array of the arrays [1] and [1, 2]. May end the process.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_v2_value_forKey_at_count(_ r: Recorder) {
    let a = NSArray(array: [nums([1]), nums([1, 2])])
    let v = a.value(forKey: "@count")
    r.record("is_array", v is NSArray)
    r.record("values", (v as? NSArray).map { ints($0) })
    r.record("int", int(v))
}
