// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_date_only_with_time_in_text(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2016-06-13T16:00:00Z")?.timeIntervalSinceReferenceDate)
}
