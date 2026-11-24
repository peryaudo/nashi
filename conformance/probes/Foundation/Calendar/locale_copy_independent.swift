// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_locale_copy_independent(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var copy = cal
    copy.locale = Locale(identifier: "de_DE")
    r.record("original", cal.locale?.identifier)
    r.record("copy", copy.locale?.identifier)
}
