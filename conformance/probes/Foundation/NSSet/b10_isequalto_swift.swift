// SPDX-License-Identifier: Apache-2.0
// B10: isEqual(to:) of an NSSet made with init(array:) with the Swift set.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b10_isequalto_swift(_ r: Recorder) {
    let v: Set<String> = ["a", "b"]
    r.record("equal", sset(["a", "b"]).isEqual(to: v))
}
