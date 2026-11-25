// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_matches_configured_formatter(_ r: Recorder) {
    let zone = TimeZone(identifier: "GMT")!
    let options: ISO8601DateFormatter.Options = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime, .withTimeZone]
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    let f = ISO8601DateFormatter()
    f.timeZone = zone
    f.formatOptions = options
    r.record("instance", f.string(from: date))
    r.record("type", ISO8601DateFormatter.string(from: date, timeZone: zone, formatOptions: options))
}
