// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_add_time_interval_copy_independent(_ r: Recorder) {
    var date = Date(timeIntervalSinceReferenceDate: 100)
    let copy = date
    date.addTimeInterval(11)
    r.record("mutated", date.timeIntervalSinceReferenceDate)
    r.record("copy", copy.timeIntervalSinceReferenceDate)
}
