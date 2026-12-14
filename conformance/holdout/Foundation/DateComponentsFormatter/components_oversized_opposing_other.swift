// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_oversized_opposing_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month]
    let parts = [
        DateComponents(year: 2_000_000_000, month: -2_100_000_000),
        DateComponents(year: -1_500_000_000, month: 1_900_000_005),
    ]
    r.record("texts", parts.map { f.string(from: $0) })
}
