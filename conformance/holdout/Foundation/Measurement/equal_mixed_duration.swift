// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_mixed_duration(_ r: Recorder) {
    let hours = Measurement(value: 1.5, unit: UnitDuration.hours)
    let minutes = Measurement(value: 90, unit: UnitDuration.minutes)
    let seconds = Measurement(value: 5401, unit: UnitDuration.seconds)
    r.record("hoursMinutes", hours == minutes)
    r.record("minutesHours", minutes == hours)
    r.record("hoursSeconds", hours == seconds)
    r.record("notEqual", hours != seconds)
}
