// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_secondsFromGMT_for(_ r: Recorder) {
    let f: (TimeZone, Date) -> (Int, Int) = { ($0.secondsFromGMT(for: $1), $0.secondsFromGMT()) }
    _ = f
    r.record("compiled", true)
}
