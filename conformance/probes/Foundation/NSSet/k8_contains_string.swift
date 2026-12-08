// SPDX-License-Identifier: Apache-2.0
// K8: whether s.contains("a") builds on an NSSet without ambiguity; the answer.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k8_contains_string(_ r: Recorder) {
    let s = sset(["a", "b"])
    r.record("contains", s.contains("a"))
}
