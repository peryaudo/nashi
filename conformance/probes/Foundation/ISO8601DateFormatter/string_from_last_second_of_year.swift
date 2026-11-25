// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_last_second_of_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 504921599)))  // 2016-12-31T23:59:59Z
}
