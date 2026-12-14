// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_nonfinite_date_from_end_nan(_ r: Recorder) {
    let nonfinite = Date(timeIntervalSinceReferenceDate: .nan)
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]
    r.record("result", formatter.string(from: Date(timeIntervalSinceReferenceDate: 0), to: nonfinite))
}
