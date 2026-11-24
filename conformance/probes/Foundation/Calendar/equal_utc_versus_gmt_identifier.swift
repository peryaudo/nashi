// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_equal_utc_versus_gmt_identifier(_ r: Recorder) {
    var a = Calendar(identifier: .gregorian)
    a.timeZone = TimeZone(identifier: "UTC")!
    a.locale = Locale(identifier: "en_US")
    var b = Calendar(identifier: .gregorian)
    b.timeZone = TimeZone(identifier: "UTC")!
    b.locale = Locale(identifier: "en_US")
    a.timeZone = TimeZone(identifier: "UTC")!
    b.timeZone = TimeZone(identifier: "GMT")!
    r.record("equal", a == b)
}
