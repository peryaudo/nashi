// SPDX-License-Identifier: Apache-2.0
// C8: init(objects:) with three distinct strings: count and members.
import Foundation
import ProbeKit

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

func probe_Foundation_NSSet_c8_objects_three_strings(_ r: Recorder) {
    let s = NSSet(objects: "a", "b", "c")
    r.record("count", s.count)
    r.record("members", strs(s.allObjects))
}
