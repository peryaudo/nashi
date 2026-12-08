// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_objects_at: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_objects_at(_ r: Recorder) {
    let f: (NSOrderedSet, IndexSet) -> [Any] = { $0.objects(at: $1) }
    _ = f
    r.record("compiled", true)
}
