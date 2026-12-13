// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_init_secondsFromGMT(_ r: Recorder) {
    let f: (Int) -> TimeZone? = { TimeZone(secondsFromGMT: $0) }
    _ = f
    r.record("compiled", true)
}
