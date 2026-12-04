// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) and == of an NSDictionary with an NSArray.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_q2_isEqual_array(_ r: Recorder) {
    let d = native([("a", num(1))])
    let a = NSArray(array: [num(1)])
    r.record("isEqual", d.isEqual(a))
    r.record("equals", (d as NSObject) == (a as NSObject))
}
