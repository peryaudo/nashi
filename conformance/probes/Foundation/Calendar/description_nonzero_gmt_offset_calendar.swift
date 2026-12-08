// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_description_nonzero_gmt_offset_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(secondsFromGMT: 3600)!
    cal.locale = Locale(identifier: "en_US")
    r.record("plus3600", cal.description)
    cal.timeZone = TimeZone(identifier: "GMT+8")!
    r.record("gmtPlus8", cal.description)
}
