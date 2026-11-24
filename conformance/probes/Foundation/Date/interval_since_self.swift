// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_self(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 777.25)
    let interval = date.timeIntervalSince(date)
    r.record("interval", interval)
    r.record("signIsMinus", interval.sign == .minus)
}
