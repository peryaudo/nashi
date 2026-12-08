// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.count(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_count_for(_ r: Recorder) {
    let f: (NSCountedSet, Any) -> Int = { $0.count(for: $1) }
    _ = f
    r.record("compiled", true)
}
