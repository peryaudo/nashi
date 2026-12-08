// SPDX-License-Identifier: Apache-2.0
// K: whether Set<NSOrderedSet> builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k9_swift_set_of_ordered_sets(_ r: Recorder) {
    let f: () -> Void = {
        var z = Set<NSOrderedSet>()
        z.insert(NSOrderedSet())
    }
    _ = f
    r.record("compiled", true)
}
