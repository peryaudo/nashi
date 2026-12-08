// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_add: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_add(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Any) -> Void = { $0.add($1) }
    _ = f
    r.record("compiled", true)
}
