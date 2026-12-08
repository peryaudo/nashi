// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_underestimatedCount: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_underestimatedCount(_ r: Recorder) {
    let f: (NSOrderedSet) -> Int = { $0.underestimatedCount }
    _ = f
    r.record("compiled", true)
}
