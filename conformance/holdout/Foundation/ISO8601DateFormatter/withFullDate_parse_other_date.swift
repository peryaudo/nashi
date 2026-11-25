// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withFullDate_parse, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFullDate_parse_other_date(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate]
    r.record("date", f.date(from: "2019-11-05")?.timeIntervalSinceReferenceDate)
}
