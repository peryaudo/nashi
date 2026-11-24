// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_equal_different_locale(_ r: Recorder) {
    var a = Calendar(identifier: .gregorian)
    a.timeZone = TimeZone(identifier: "UTC")!
    a.locale = Locale(identifier: "en_US")
    var b = Calendar(identifier: .gregorian)
    b.timeZone = TimeZone(identifier: "UTC")!
    b.locale = Locale(identifier: "en_US")
    b.locale = Locale(identifier: "fr_FR")
    r.record("equal", a == b)
}
