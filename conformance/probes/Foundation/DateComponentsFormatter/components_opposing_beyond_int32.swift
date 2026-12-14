// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_opposing_beyond_int32(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month]
    let parts = [
        DateComponents(year: 2_147_483_648, month: -1),
        DateComponents(year: 1, month: -2_147_483_649),
        DateComponents(year: -2_147_483_649, month: 1),
        DateComponents(year: -1, month: 2_147_483_648),
    ]
    r.record("texts", parts.map { f.string(from: $0) })
}
