// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_object_at: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_object_at(_ r: Recorder) {
    let f: (NSOrderedSet, Int) -> Any = { $0.object(at: $1) }
    _ = f
    r.record("compiled", true)
}
