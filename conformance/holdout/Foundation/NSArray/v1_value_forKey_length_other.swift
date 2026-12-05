// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey: "length") on the strings wxyz, , q.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_v1_value_forKey_length_other(_ r: Recorder) {
    let v = strs(["wxyz", "", "q"]).value(forKey: "length")
    r.record("values", (v as? NSArray).map { ints($0) })
}
