// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_isDaylightSavingTime_for(_ r: Recorder) {
    let f: (NSTimeZone, Date) -> Bool = { $0.isDaylightSavingTime(for: $1) }
    _ = f
    r.record("compiled", true)
}
