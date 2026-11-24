// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_large(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 1e17)
    r.record("smallAdditionLost", date.addingTimeInterval(1) == date)
    r.record("sinceReference", date.addingTimeInterval(1e17).timeIntervalSinceReferenceDate)
    r.record("overflow", Date(timeIntervalSinceReferenceDate: -Double.greatestFiniteMagnitude).addingTimeInterval(-Double.greatestFiniteMagnitude).timeIntervalSinceReferenceDate)
}
