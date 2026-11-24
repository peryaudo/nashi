// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeZone_set_get_fixed_offset(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone(secondsFromGMT: 19800)!
    r.record("identifier", f.timeZone?.identifier)
    r.record("seconds", f.timeZone?.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 0)))
}
