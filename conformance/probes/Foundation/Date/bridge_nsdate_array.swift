// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_array(_ r: Recorder) {
    let dates = [Date(timeIntervalSinceReferenceDate: 1), Date(timeIntervalSinceReferenceDate: -2.5)]
    let objects = dates as [NSDate]
    let back = objects as [Date]
    r.record("count", back.count)
    r.record("intervals", back.map { $0.timeIntervalSinceReferenceDate })
}
