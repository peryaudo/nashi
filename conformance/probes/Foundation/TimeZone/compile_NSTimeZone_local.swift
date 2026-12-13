// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_local(_ r: Recorder) {
    let f: () -> TimeZone = { NSTimeZone.local }
    _ = f
    r.record("compiled", true)
}
