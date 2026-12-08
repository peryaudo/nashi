// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_insert_at_2: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_insert_at_2(_ r: Recorder) {
    let f: (NSMutableOrderedSet, [Any], IndexSet) -> Void = { $0.insert($1, at: $2) }
    _ = f
    r.record("compiled", true)
}
