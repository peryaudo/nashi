// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of two dictionaries whose values are equal NSArrays of different objects.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_q2_isEqual_equal_array_values(_ r: Recorder) {
    let a1 = NSArray(array: [str("x"), num(1)])
    let a2 = NSArray(array: [NSMutableString(string: "x"), NSNumber(value: 1.0)])
    let d1 = native([("a", a1)])
    let d2 = native([("a", a2)])
    r.record("arrays_identical", a1 === a2)
    r.record("isEqual", d1.isEqual(d2))
}
