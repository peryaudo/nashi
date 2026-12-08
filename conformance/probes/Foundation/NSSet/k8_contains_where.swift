// SPDX-License-Identifier: Apache-2.0
// K8: whether s.contains(where:) builds on an NSSet; the answer.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k8_contains_where(_ r: Recorder) {
    let s = sset(["a", "b"])
    r.record("contains", s.contains(where: { _ in true }))
}
