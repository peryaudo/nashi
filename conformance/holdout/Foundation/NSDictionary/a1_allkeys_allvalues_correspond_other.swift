// SPDX-License-Identifier: Apache-2.0
// A1: whether object(forKey: allKeys[i]) is equal to allValues[i] for every i.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_a1_allkeys_allvalues_correspond_other(_ r: Recorder) {
    let d = native([("m", num(10)), ("n", num(20)), ("o", num(30)), ("p", num(40)), ("q", num(50)), ("r", num(60)), ("s", num(70))])
    let keys = d.allKeys
    let values = d.allValues
    var agree = keys.count == values.count
    for i in 0..<min(keys.count, values.count) {
        let v = d.object(forKey: keys[i]) as AnyObject?
        agree = agree && (v?.isEqual(values[i]) ?? false)
    }
    r.record("agree", agree)
}
