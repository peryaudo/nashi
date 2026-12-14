// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_nonfinite_date_reference_set_negative_infinity(_ r: Recorder) {
    let nonfinite = Date(timeIntervalSinceReferenceDate: -.infinity)
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]
    formatter.referenceDate = nonfinite
    r.record("result", formatter.referenceDate.map { !$0.timeIntervalSinceReferenceDate.isFinite })
}
