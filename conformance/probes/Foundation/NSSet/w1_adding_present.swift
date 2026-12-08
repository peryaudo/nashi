// SPDX-License-Identifier: Apache-2.0
// W1: adding(_:) on {a, b} with a: the result's count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_w1_adding_present(_ r: Recorder) {
    let s = sset(["a", "b"])
    r.record("count", s.adding(str("a")).count)
}
