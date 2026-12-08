// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.underestimatedCount: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_underestimatedCount(_ r: Recorder) {
    let f: (NSSet) -> Int = { $0.underestimatedCount }
    _ = f
    r.record("compiled", true)
}
