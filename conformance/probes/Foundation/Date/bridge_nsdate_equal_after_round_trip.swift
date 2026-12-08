// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_equal_after_round_trip(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 1_000_000_000.25)
    let back = (date as NSDate) as Date
    r.record("equal", back == date)
    r.record("hashEqual", back.hashValue == date.hashValue)
}
