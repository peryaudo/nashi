// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_overflow(_ r: Recorder) {
    let largest = Double.greatestFiniteMagnitude
    let date = Date(timeIntervalSinceReferenceDate: largest)
    r.record("doubled", date.addingTimeInterval(largest).timeIntervalSinceReferenceDate)
    r.record("plusOneUnchanged", date.addingTimeInterval(1) == date)
}
