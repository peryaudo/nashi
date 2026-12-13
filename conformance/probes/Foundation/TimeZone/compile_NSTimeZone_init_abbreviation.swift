// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_init_abbreviation(_ r: Recorder) {
    let f: (String) -> NSTimeZone? = { NSTimeZone(abbreviation: $0) }
    _ = f
    r.record("compiled", true)
}
