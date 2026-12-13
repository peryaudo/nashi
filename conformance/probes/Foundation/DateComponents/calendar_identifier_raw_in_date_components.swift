// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_calendar_identifier_raw_in_date_components(_ r: Recorder) {
    let n = NSDateComponents()
    n.calendar = NSCalendar(identifier: NSCalendar.Identifier(rawValue: "gregorian")) as Calendar?
    n.year = 2024; n.month = 2; n.day = 29
    r.record("valid", n.isValidDate)
    let m = NSDateComponents()
    m.calendar = NSCalendar(identifier: NSCalendar.Identifier(rawValue: "bogus")) as Calendar?
    r.record("nilCalendar", m.calendar == nil)
}
