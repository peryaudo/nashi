// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_time_only_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withTime, .withColonSeparatorInTime, .withFractionalSeconds]
    r.record("date", f.date(from: "16:00:00.250")?.timeIntervalSinceReferenceDate)
}
