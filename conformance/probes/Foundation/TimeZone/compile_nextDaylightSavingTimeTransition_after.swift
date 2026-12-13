// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_nextDaylightSavingTimeTransition_after(_ r: Recorder) {
    let f: (TimeZone, Date) -> Date? = { $0.nextDaylightSavingTimeTransition(after: $1) }
    _ = f
    r.record("compiled", true)
}
