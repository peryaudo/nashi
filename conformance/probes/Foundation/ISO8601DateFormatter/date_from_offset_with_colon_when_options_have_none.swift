// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_offset_with_colon_when_options_have_none(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withMonth, .withDay, .withTime, .withTimeZone]
    r.record("date", f.date(from: "20160614T010000+09:00")?.timeIntervalSinceReferenceDate)
}
