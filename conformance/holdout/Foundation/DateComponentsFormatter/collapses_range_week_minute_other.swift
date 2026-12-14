// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_week_minute_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.weekOfMonth, .minute]
    f.collapsesLargestUnit = true
    r.record("texts", stride(from: 1209600, through: 1814400, by: 600).map { f.string(from: TimeInterval($0)) })
    r.record("opening", stride(from: 1209600, through: 1216800, by: 60).map { f.string(from: TimeInterval($0)) })
    r.record("closing", stride(from: 1807200, through: 1814400, by: 60).map { f.string(from: TimeInterval($0)) })
}
