// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_default_timeZone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    r.record("isNil", f.timeZone == nil)
    r.record("identifier", f.timeZone?.identifier)
    r.record("secondsFromGMT", f.timeZone?.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 487526400)))
}
