// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_string_time_interval_page_example(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.minute]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    r.record("s300", f.string(from: TimeInterval(300)))
}
