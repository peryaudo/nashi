// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_ordinality_minute_in_hour(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771674400)  // 2025-06-15T10:00:00Z
    r.record("ordinal", cal.ordinality(of: .minute, in: .hour, for: date))
}
