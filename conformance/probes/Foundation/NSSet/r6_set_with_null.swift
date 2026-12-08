// SPDX-License-Identifier: Apache-2.0
// R6: an NSSet holding NSNull() and a string, round trip with NSNull.self allowed: count and contains.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r6_set_with_null(_ r: Recorder) {
    let s = NSSet(array: [NSNull(), str("a")])
    let data = archive(s)
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self, NSNull.self, NSString.self], from: data) as? NSSet
    r.record("count", back?.count)
    r.record("contains_null", back?.contains(NSNull()))
}
