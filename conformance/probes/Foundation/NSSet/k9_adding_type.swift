// SPDX-License-Identifier: Apache-2.0
// K9: whether adding(_:) binds to Set<AnyHashable> without a cast; the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k9_adding_type(_ r: Recorder) {
    let s = sset(["b"])
    let x: Set<AnyHashable> = s.adding("a")
    r.record("count", x.count)
}
