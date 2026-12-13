// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_daylightSavingTimeOffset(_ r: Recorder) {
    let f: (NSTimeZone) -> TimeInterval = { $0.daylightSavingTimeOffset }
    _ = f
    r.record("compiled", true)
}
