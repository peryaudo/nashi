// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe formatOptions_example_space_between_date_and_time, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_example_space_between_date_and_time_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullDate, .withFullTime, .withSpaceBetweenDateAndTime]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415)))  // 2019-11-05T08:30:15Z
}
