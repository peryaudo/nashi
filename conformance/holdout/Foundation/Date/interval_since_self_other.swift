// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_self_other(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: -12.5)
    let interval = date.timeIntervalSince(date)
    r.record("interval", interval)
    r.record("signIsMinus", interval.sign == .minus)
    r.record("distanceSignIsMinus", date.distance(to: date).sign == .minus)
    r.record("epochSinceReference", Date(timeIntervalSince1970: 0).timeIntervalSince(Date(timeIntervalSinceReferenceDate: 100)))
}
