// SPDX-License-Identifier: Apache-2.0
// C13: a Swift struct that is not Hashable as a member: count of two values with equal fields.
import Foundation
import ProbeKit

/// A Swift struct of the probe that is not Hashable.
private struct Plain {
    let v: Int
    init(_ v: Int) { self.v = v }
}

func probe_Foundation_NSSet_c13_struct_not_hashable(_ r: Recorder) {
    let s = NSSet(array: [Plain(1), Plain(1)])
    r.record("count", s.count)
}
