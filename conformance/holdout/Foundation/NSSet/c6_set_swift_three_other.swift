// SPDX-License-Identifier: Apache-2.0
// C6: NSSet(set:) from a Swift Set<String> of five: count and members.
import Foundation
import ProbeKit

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

func probe_Foundation_NSSet_c6_set_swift_three_other(_ r: Recorder) {
    let v: Set<String> = ["k", "l", "m", "n", "o"]
    let s = NSSet(set: v)
    r.record("count", s.count)
    r.record("members", strs(s.allObjects))
}
