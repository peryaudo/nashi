// SPDX-License-Identifier: Apache-2.0
// R1: an NSSet of a, b and 1 archived and unarchived: whether it equals the original and is mutable.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r1_round_trip_mixed(_ r: Recorder) {
    let s = NSSet(array: [str("a"), str("b"), num(1)])
    let data = archive(s)
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self, NSString.self, NSNumber.self], from: data)
    r.record("is_nil", back == nil)
    r.record("equal", (back as? NSSet)?.isEqual(s) ?? false)
    r.record("is_nsmutableset", kind(back, NSMutableSet.self))
}
