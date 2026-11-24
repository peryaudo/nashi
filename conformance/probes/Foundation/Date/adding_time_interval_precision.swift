// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_precision(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.3)
    r.record("isSum", date.addingTimeInterval(0.1).timeIntervalSinceReferenceDate == 0.3 + 0.1)
    r.record("backIsOriginal", date.addingTimeInterval(0.1).addingTimeInterval(-0.1) == date)
    r.record("backIsArithmetic", date.addingTimeInterval(0.1).addingTimeInterval(-0.1).timeIntervalSinceReferenceDate == (0.3 + 0.1) - 0.1)
}
