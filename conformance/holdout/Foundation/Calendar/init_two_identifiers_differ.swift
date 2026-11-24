// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_init_two_identifiers_differ(_ r: Recorder) {
    var a = Calendar(identifier: .gregorian)
    var b = Calendar(identifier: .iso8601)
    a.timeZone = TimeZone(identifier: "UTC")!
    b.timeZone = TimeZone(identifier: "UTC")!
    a.locale = Locale(identifier: "en_US")
    b.locale = Locale(identifier: "en_US")
    r.record("equal", a == b)
}
