// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_setObject_at: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_setObject_at(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Any, Int) -> Void = { $0.setObject($1, at: $2) }
    _ = f
    r.record("compiled", true)
}
