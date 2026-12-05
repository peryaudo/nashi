// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey: "n") on the dictionaries [n: 1], [n: 2], [m: 3]: kind, count, values, NSNull.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

func probe_Foundation_NSArray_v1_value_forKey_dictionaries(_ r: Recorder) {
    let a = NSArray(array: [["n": 1], ["n": 2], ["m": 3]] as [Any])
    let v = a.value(forKey: "n")
    let arr = v as? NSArray
    r.record("is_array", v is NSArray)
    r.record("count", arr?.count)
    r.record("first_two", arr.map { [int($0.object(at: 0)), int($0.object(at: 1))] })
    r.record("third_is_null", arr.map { $0.object(at: 2) is NSNull })
}
