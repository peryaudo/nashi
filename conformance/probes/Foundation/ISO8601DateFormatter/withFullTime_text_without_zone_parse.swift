// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFullTime_text_without_zone_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate, .withFullTime]
    r.record("date", f.date(from: "2016-06-13T16:00:00")?.timeIntervalSinceReferenceDate)
}
