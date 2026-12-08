// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_index_of: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_index_of(_ r: Recorder) {
    let f: (NSOrderedSet, Any) -> Int = { $0.index(of: $1) }
    _ = f
    r.record("compiled", true)
}
