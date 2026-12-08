// SPDX-License-Identifier: Apache-2.0
// R3: a counted set holding a three times and b once, unarchived with NSCountedSet.self allowed: class, count, counters.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r3_counted_allowed(_ r: Recorder) {
    let c = cset(["a", "a", "a", "b"])
    let data = archive(c)
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSCountedSet.self, NSString.self], from: data)
    r.record("is_nscountedset", kind(back, NSCountedSet.self))
    r.record("count", (back as? NSSet)?.count)
    r.record("count_for_a", (back as? NSCountedSet)?.count(for: "a"))
    r.record("count_for_b", (back as? NSCountedSet)?.count(for: "b"))
}
