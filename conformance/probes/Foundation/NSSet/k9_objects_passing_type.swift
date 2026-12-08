// SPDX-License-Identifier: Apache-2.0
// K9: whether objects(passingTest:) binds to Set<AnyHashable> without a cast; the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k9_objects_passing_type(_ r: Recorder) {
    let s = sset(["a", "b"])
    let o: Set<AnyHashable> = s.objects(passingTest: { _, _ in true })
    r.record("count", o.count)
}
