// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_negative(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 100)
    let date = Date(timeInterval: -250, since: base)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
    r.record("earlierThanBase", date < base)
}
