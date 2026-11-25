// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withDay_with_month_is_day_of_month(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withMonth, .withDay]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 486648000)))  // 2016-06-03T12:00:00Z
}
