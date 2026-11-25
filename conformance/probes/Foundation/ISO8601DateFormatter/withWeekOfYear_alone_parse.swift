// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withWeekOfYear_alone_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withWeekOfYear]
    r.record("date", f.date(from: "W24")?.timeIntervalSinceReferenceDate)
}
