// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withTimeZone_after_date_only_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate, .withTimeZone]
    r.record("date", f.date(from: "2016-06-14+0900")?.timeIntervalSinceReferenceDate)
}
