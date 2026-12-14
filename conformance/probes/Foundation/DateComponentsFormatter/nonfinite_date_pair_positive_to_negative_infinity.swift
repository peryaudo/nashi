// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_nonfinite_date_pair_positive_to_negative_infinity(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]
    let start = Date(timeIntervalSinceReferenceDate: .infinity)
    let end = Date(timeIntervalSinceReferenceDate: -.infinity)
    r.record("result", formatter.string(from: start, to: end))
}
