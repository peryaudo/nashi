// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_before_reference_date(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: -992490140)))  // 1969-07-20T20:17:40Z
}
