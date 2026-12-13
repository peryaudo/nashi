// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_referenceDate_dst_day(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 7804800)
    r.record("s82800", f.string(from: TimeInterval(82800)))
}
