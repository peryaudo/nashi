// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_opposing_moderate_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month]
    let parts = [
        DateComponents(year: 50, month: -599),
        DateComponents(year: -75, month: 905),
        DateComponents(year: 700, month: -8_401),
    ]
    r.record("texts", parts.map { f.string(from: $0) })
}
