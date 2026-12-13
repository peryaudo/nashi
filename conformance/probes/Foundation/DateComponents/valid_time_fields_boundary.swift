// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_time_fields_boundary(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    func v(_ h: Int?, _ m: Int?, _ s: Int?) -> Bool { DateComponents(calendar: cal, year: 2024, month: 3, day: 9, hour: h, minute: m, second: s).isValidDate }
    r.record("hour23", v(23, 59, 59))
    r.record("hour24", v(24, 0, 0))
    r.record("minute60", v(0, 60, 0))
    r.record("second60", v(0, 0, 60))
}
