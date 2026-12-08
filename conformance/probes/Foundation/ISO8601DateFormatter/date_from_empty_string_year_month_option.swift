// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_empty_string_year_month_option(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withMonth]
    r.record("pattern", f.string(from: Date(timeIntervalSinceReferenceDate: 0)))
    r.record("emptyText", f.date(from: "")?.timeIntervalSinceReferenceDate)
}
