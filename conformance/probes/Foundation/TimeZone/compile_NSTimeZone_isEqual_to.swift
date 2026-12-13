// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_isEqual_to(_ r: Recorder) {
    let f: (NSTimeZone, TimeZone) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
