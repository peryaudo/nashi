// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSTimeZone_secondsFromGMT_for(_ r: Recorder) {
    let f: (NSTimeZone, Date) -> Int = { $0.secondsFromGMT(for: $1) }; _ = f
    r.record("compiled", true)
}
