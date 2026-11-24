// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_add_time_interval_negative(_ r: Recorder) {
    var date = Date(timeIntervalSinceReferenceDate: 100)
    date.addTimeInterval(-160.5)
    r.record("sinceReference", date.timeIntervalSinceReferenceDate)
}
