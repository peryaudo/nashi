// SPDX-License-Identifier: Apache-2.0
// R2: an NSMutableSet archived and unarchived with NSMutableSet.self among the classes: is nil and mutability.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r2_mutable_source_allow_nsmutableset(_ r: Recorder) {
    let m = mset(["a", "b"])
    let data = archive(m)
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMutableSet.self, NSString.self], from: data)
    r.record("is_nil", back == nil)
    r.record("is_nsmutableset", kind(back, NSMutableSet.self))
    r.record("count", (back as? NSSet)?.count)
}
