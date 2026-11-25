// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_ordinal_day, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_ordinal_day_other_day(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withDay, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2019-309")?.timeIntervalSinceReferenceDate)
}
