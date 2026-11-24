// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_chain(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 0)
    let result = date.addingTimeInterval(86400).addingTimeInterval(-3600).addingTimeInterval(0.5)
    r.record("since1970", result.timeIntervalSince1970)
    r.record("sinceStart", result.timeIntervalSince(date))
}
