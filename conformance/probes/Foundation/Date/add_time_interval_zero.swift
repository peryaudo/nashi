// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_add_time_interval_zero(_ r: Recorder) {
    let original = Date(timeIntervalSinceReferenceDate: 31.5)
    var date = original
    date.addTimeInterval(0)
    r.record("unchanged", date == original)
}
