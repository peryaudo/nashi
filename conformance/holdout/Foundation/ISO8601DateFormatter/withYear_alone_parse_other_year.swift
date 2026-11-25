// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withYear_alone_parse, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withYear_alone_parse_other_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear]
    r.record("date", f.date(from: "2019")?.timeIntervalSinceReferenceDate)
}
