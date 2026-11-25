// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withColonSeparatorInTime_text_without_colons_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withTime, .withColonSeparatorInTime]
    r.record("date", f.date(from: "160000")?.timeIntervalSinceReferenceDate)
}
