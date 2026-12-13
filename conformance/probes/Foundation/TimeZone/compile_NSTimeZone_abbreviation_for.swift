// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_abbreviation_for(_ r: Recorder) {
    let f: (NSTimeZone, Date) -> String? = { $0.abbreviation(for: $1) }
    _ = f
    r.record("compiled", true)
}
