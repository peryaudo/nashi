// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_opposing_unformatted(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month]
    let parts = [
        DateComponents(year: 3_000_000_000, month: -36_000_000_000),
        DateComponents(year: 2_147_483_648, month: -1),
        DateComponents(year: 2_147_483_647, month: -2_147_483_648),
    ]
    r.record("years", parts.map { $0.year })
    r.record("months", parts.map { $0.month })
}
