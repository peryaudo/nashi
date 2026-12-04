// SPDX-License-Identifier: Apache-2.0
// X3: a dictionary whose values are NSMutableDictionarys compared with isEqual(_:) to one of equal immutable dictionaries.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_x3_mutable_values_isEqual_other(_ r: Recorder) {
    let withMutable = native([("p", mutable([("n", num(3))])), ("q", mutable([("n", num(4))]))])
    let withImmutable = native([("p", native([("n", num(3))])), ("q", native([("n", num(4))]))])
    r.record("equal", withMutable.isEqual(withImmutable))
}
