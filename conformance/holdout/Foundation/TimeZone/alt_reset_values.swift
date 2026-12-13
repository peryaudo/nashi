// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_reset_values(_ r: Recorder) {
    let before = TimeZone.current
    let auto = TimeZone.autoupdatingCurrent
    NSTimeZone.resetSystemTimeZone()
    r.record("beforeEquals", before == TimeZone.current)
    r.record("autoEquals", auto == TimeZone.autoupdatingCurrent)
    r.record("offset", NSTimeZone.system.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 0)))
}
