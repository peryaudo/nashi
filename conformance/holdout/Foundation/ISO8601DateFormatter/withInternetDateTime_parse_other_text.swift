// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withInternetDateTime_parse, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withInternetDateTime_parse_other_text(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime]
    r.record("date", f.date(from: "2019-11-05T01:30:15-07:00")?.timeIntervalSinceReferenceDate)
}
