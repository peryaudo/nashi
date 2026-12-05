// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.underestimatedCount: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_underestimatedCount(_ r: Recorder) {
    let f: (NSArray) -> Int = { $0.underestimatedCount }
    _ = f
    r.record("compiled", true)
}
