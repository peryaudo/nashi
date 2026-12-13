// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_init_forSecondsFromGMT(_ r: Recorder) {
    let f: (Int) -> NSTimeZone = { NSTimeZone(forSecondsFromGMT: $0) }
    _ = f
    r.record("compiled", true)
}
