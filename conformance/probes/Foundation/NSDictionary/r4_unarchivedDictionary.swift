// SPDX-License-Identifier: Apache-2.0
// R4: unarchivedDictionary(ofKeyClass:objectClass:from:) of the archive of {"a": 1}: the count and the value.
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

func probe_Foundation_NSDictionary_r4_unarchivedDictionary(_ r: Recorder) {
    let d = native([("a", num(1))])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: d, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass: NSString.self, objectClass: NSNumber.self, from: data)
        r.record("threw", false)
        r.record("count", back?.count)
        r.record("value", back?[str("a")]?.intValue)
    } catch {
        r.record("threw", true)
    }
}
