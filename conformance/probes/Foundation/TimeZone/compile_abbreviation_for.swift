// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_abbreviation_for(_ r: Recorder) {
    let f: (TimeZone, Date) -> (String?, String?) = { ($0.abbreviation(for: $1), $0.abbreviation()) }
    _ = f
    r.record("compiled", true)
}
