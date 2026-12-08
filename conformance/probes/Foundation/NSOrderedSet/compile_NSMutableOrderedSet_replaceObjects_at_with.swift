// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_replaceObjects_at_with: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_replaceObjects_at_with(_ r: Recorder) {
    let f: (NSMutableOrderedSet, IndexSet, [Any]) -> Void = { $0.replaceObjects(at: $1, with: $2) }
    _ = f
    r.record("compiled", true)
}
