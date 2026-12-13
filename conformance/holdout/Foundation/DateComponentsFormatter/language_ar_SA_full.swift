// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_ar_SA_full(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "ar_SA")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    r.record("s7500", f.string(from: TimeInterval(7500)))
}
