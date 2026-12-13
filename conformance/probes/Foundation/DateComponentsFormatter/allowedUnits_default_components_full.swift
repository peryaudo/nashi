// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_allowedUnits_default_components_full(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    r.record("yearMonth", f.string(from: DateComponents(year: 1, month: 2)))
    r.record("dayHour", f.string(from: DateComponents(day: 2, hour: 3)))
    r.record("minuteSecond", f.string(from: DateComponents(minute: 4, second: 5)))
}
