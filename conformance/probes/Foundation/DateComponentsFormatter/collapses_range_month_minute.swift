// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_month_minute(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.month, .minute]
    f.collapsesLargestUnit = true
    r.record("texts", stride(from: 2678400, through: 5097600, by: 3600).map { f.string(from: TimeInterval($0)) })
    r.record("opening", stride(from: 2678400, through: 2685600, by: 60).map { f.string(from: TimeInterval($0)) })
    r.record("closing", stride(from: 5090400, through: 5097600, by: 60).map { f.string(from: TimeInterval($0)) })
}
