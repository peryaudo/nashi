// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_moveObjects_at_to: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_moveObjects_at_to(_ r: Recorder) {
    let f: (NSMutableOrderedSet, IndexSet, Int) -> Void = { $0.moveObjects(at: $1, to: $2) }
    _ = f
    r.record("compiled", true)
}
