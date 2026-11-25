// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withMonth_with_year_without_dash, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withMonth_with_year_without_dash_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withMonth]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415)))  // 2019-11-05T08:30:15Z
}
