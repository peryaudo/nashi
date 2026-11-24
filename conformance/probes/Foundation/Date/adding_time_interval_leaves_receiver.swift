// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_leaves_receiver(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 100)
    _ = date.addingTimeInterval(500)
    r.record("receiver", date.timeIntervalSinceReferenceDate)
}
