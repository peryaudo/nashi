// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_abbreviation(_ r: Recorder) {
    let f: (NSTimeZone) -> String? = { $0.abbreviation }
    _ = f
    r.record("compiled", true)
}
