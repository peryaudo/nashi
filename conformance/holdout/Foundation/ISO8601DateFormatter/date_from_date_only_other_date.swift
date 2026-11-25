// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_date_only, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_date_only_other_date(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2019-11-05")?.timeIntervalSinceReferenceDate)
}
