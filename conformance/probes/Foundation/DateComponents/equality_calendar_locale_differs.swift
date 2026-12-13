// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_calendar_locale_differs(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var other = cal
    other.locale = Locale(identifier: "ja_JP")
    r.record("localeDiffers", DateComponents(calendar: cal, year: 1) == DateComponents(calendar: other, year: 1))
}
