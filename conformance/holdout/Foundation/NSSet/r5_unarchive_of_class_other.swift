// SPDX-License-Identifier: Apache-2.0
// R5: unarchivedObject(ofClass: NSSet.self, from:) of a set of three strings: count and members.
import Foundation
import ProbeKit

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r5_unarchive_of_class_other(_ r: Recorder) {
    let data = archive(sset(["u", "v", "w"]))
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSSet.self, from: data)
    r.record("count", back?.count)
    r.record("members", strs(back?.allObjects ?? []))
}
