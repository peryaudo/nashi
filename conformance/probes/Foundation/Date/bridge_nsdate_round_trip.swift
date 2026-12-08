// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_round_trip(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 12.5)
    let object = date as NSDate
    let back = object as Date
    r.record("interval", back.timeIntervalSinceReferenceDate)
}
