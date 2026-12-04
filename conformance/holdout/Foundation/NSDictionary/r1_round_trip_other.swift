// SPDX-License-Identifier: Apache-2.0
// R1: a secure keyed archive of a dictionary and its unarchiving with NSDictionary, NSString, NSNumber allowed: whether the round trip is equal.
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

func probe_Foundation_NSDictionary_r1_round_trip_other(_ r: Recorder) {
    let d = native([("x", num(2)), ("y", str("z")), ("w", NSNumber(value: 0.25))])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: d, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSDictionary.self, NSString.self, NSNumber.self], from: data)
        r.record("threw", false)
        r.record("equal", (back as? NSDictionary)?.isEqual(d) ?? false)
    } catch {
        r.record("threw", true)
    }
}
