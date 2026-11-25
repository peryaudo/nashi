// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_time_only, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_time_only_other_time(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withTime, .withColonSeparatorInTime]
    r.record("date", f.date(from: "08:30:15")?.timeIntervalSinceReferenceDate)
}
