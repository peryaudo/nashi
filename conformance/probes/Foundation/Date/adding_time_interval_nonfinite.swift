// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_adding_time_interval_nonfinite(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 100)
    r.record("infinity", date.addingTimeInterval(.infinity).timeIntervalSinceReferenceDate)
    r.record("negativeInfinity", date.addingTimeInterval(-.infinity).timeIntervalSinceReferenceDate)
    r.record("nan", date.addingTimeInterval(.nan).timeIntervalSinceReferenceDate)
}
