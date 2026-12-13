// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_without_calendar_is_nil(_ r: Recorder) {
    let c = DateComponents(year: 2024, month: 3, day: 9)
    r.record("date", c.date == nil)
    let z = DateComponents(timeZone: TimeZone(identifier: "GMT")!, year: 2024, month: 3, day: 9)
    r.record("dateWithZoneOnly", z.date == nil)
}
