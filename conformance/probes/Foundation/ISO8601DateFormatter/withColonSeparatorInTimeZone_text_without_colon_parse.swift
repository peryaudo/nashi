// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withColonSeparatorInTimeZone_text_without_colon_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime]
    r.record("date", f.date(from: "2016-06-14T01:00:00+0900")?.timeIntervalSinceReferenceDate)
}
