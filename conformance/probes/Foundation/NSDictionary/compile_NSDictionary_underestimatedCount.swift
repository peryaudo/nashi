// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.underestimatedCount: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_underestimatedCount(_ r: Recorder) {
    let f: (NSDictionary) -> Int = { $0.underestimatedCount }
    _ = f
    r.record("compiled", true)
}
