// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_in_empty_components(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents()
    r.record("emptyIn", c.isValidDate(in: cal))
    r.record("emptyWithCalendar", DateComponents(calendar: cal).isValidDate)
}
