// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_colons_when_options_have_none(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate, .withFullTime, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2016-06-13T16:00:00Z")?.timeIntervalSinceReferenceDate)
}
