// SPDX-License-Identifier: Apache-2.0
// W1: adding(NSNull()) on {a, b}: count and whether the result contains AnyHashable(NSNull()).
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_w1_adding_null(_ r: Recorder) {
    let x = sset(["a", "b"]).adding(NSNull())
    r.record("count", x.count)
    r.record("contains_null", x.contains(AnyHashable(NSNull())))
}
