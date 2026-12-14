// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_day_hour_fall_back(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    f.collapsesLargestUnit = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 25945200)
    r.record("texts", (20...54).map { $0 * 3600 }.map { f.string(from: TimeInterval($0)) })
}
