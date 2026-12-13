// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_daylightSavingTimeOffset_for(_ r: Recorder) {
    let f: (TimeZone, Date) -> (TimeInterval, TimeInterval) = { ($0.daylightSavingTimeOffset(for: $1), $0.daylightSavingTimeOffset()) }
    _ = f
    r.record("compiled", true)
}
