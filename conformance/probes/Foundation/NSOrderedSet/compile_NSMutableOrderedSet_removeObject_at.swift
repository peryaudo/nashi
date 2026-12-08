// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_removeObject_at: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_removeObject_at(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Int) -> Void = { $0.removeObject(at: $1) }
    _ = f
    r.record("compiled", true)
}
