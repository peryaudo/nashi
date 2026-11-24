// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_fraction(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 0.7)
    let date = Date(timeInterval: 0.2, since: base)
    r.record("isSum", date.timeIntervalSinceReferenceDate == 0.7 + 0.2)
    r.record("sameAsAdding", date == base.addingTimeInterval(0.2))
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
}
