// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_round_trip(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.7)
    r.record("isSum", date.addingTimeInterval(0.2).timeIntervalSinceReferenceDate == 0.7 + 0.2)
    r.record("backIsArithmetic", date.addingTimeInterval(0.2).addingTimeInterval(-0.2).timeIntervalSinceReferenceDate == (0.7 + 0.2) - 0.2)
    r.record("receiver", date.timeIntervalSinceReferenceDate)
}
