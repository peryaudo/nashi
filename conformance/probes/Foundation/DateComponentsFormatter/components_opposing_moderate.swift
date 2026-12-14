// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_opposing_moderate(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month]
    let parts = [
        DateComponents(year: 100, month: -1_199),
        DateComponents(year: -100, month: 1_201),
        DateComponents(year: 1_000, month: -11_999),
        DateComponents(year: -1_000, month: 12_001),
        DateComponents(year: 1_000, month: -12_000),
    ]
    r.record("texts", parts.map { f.string(from: $0) })
}
