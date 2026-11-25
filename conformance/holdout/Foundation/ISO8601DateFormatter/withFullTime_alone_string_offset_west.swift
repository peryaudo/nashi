// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withFullTime_alone_string_offset, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFullTime_alone_string_offset_west(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "America/Phoenix")!
    f.formatOptions = [.withFullTime]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415)))  // 2019-11-05T08:30:15Z
}
