// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_between_1970_days(_ r: Recorder) {
    let seconds = Date.timeIntervalBetween1970AndReferenceDate
    r.record("days", seconds / 86400)
    r.record("wholeDays", seconds.truncatingRemainder(dividingBy: 86400) == 0)
}
