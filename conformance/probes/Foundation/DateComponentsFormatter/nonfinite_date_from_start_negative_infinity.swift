// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_nonfinite_date_from_start_negative_infinity(_ r: Recorder) {
    let nonfinite = Date(timeIntervalSinceReferenceDate: -.infinity)
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]
    r.record("result", formatter.string(from: nonfinite, to: Date(timeIntervalSinceReferenceDate: 2678400)))
}
