// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_replaceObject_at_with: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_replaceObject_at_with(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Int, Any) -> Void = { $0.replaceObject(at: $1, with: $2) }
    _ = f
    r.record("compiled", true)
}
