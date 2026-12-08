// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_removeObjects_at: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_removeObjects_at(_ r: Recorder) {
    let f: (NSMutableOrderedSet, IndexSet) -> Void = { $0.removeObjects(at: $1) }
    _ = f
    r.record("compiled", true)
}
