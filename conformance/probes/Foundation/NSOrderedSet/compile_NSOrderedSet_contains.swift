// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_contains: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_contains(_ r: Recorder) {
    let f: (NSOrderedSet, Any) -> Bool = { $0.contains($1) }
    _ = f
    r.record("compiled", true)
}
