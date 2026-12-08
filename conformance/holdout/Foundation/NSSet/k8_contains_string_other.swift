// SPDX-License-Identifier: Apache-2.0
// K8: s.contains("q") on the NSSet p, r.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k8_contains_string_other(_ r: Recorder) {
    let s = sset(["p", "r"])
    r.record("contains", s.contains("q"))
}
