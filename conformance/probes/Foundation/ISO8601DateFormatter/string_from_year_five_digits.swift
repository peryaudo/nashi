// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_year_five_digits(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 326439216000)))  // 12345-06-13T16:00:00Z
}
