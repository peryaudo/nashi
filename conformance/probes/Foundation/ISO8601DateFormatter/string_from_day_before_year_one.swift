// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_day_before_year_one(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    // One day before Date.distantPast (-63114076800), which the formatter writes as 0001-01-01.
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: -63114163200)))
}
