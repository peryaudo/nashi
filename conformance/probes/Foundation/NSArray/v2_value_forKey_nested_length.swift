// SPDX-License-Identifier: Apache-2.0
// V2: value(forKey: "length") on an array of the arrays ["a"] and ["a", "bb"], a key their elements answer.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_v2_value_forKey_nested_length(_ r: Recorder) {
    let a = NSArray(array: [strs(["a"]), strs(["a", "bb"])])
    let v = a.value(forKey: "length")
    let outer = v as? NSArray
    r.record("is_array", v is NSArray)
    r.record("count", outer?.count)
    r.record("elements_are_arrays", outer.map { o in (0..<o.count).map { o.object(at: $0) is NSArray } })
    r.record("values", outer.map { o in (0..<o.count).map { (o.object(at: $0) as? NSArray).map { ints($0) } } })
}
