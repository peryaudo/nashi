// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_week_only(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.weekOfMonth]
    r.record("s302399", f.string(from: TimeInterval(302399)))
    r.record("s302400", f.string(from: TimeInterval(302400)))
    r.record("s691200", f.string(from: TimeInterval(691200)))
}
