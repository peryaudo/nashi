// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_round_trip_nan(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: .nan)
    let back = (date as NSDate) as Date
    r.record("isNaN", back.timeIntervalSinceReferenceDate.isNaN)
}
