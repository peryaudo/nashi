// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_offset_without_colon_matching_options(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withMonth, .withDay, .withTime, .withTimeZone]
    r.record("date", f.date(from: "20160614T010000+0900")?.timeIntervalSinceReferenceDate)
}
