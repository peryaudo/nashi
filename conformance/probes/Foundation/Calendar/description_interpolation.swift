// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_description_interpolation(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
    cal.locale = Locale(identifier: "he_IL")
    r.record("interpolated", "\(cal)")
    r.record("sameAsDescription", "\(cal)" == cal.description)
}
