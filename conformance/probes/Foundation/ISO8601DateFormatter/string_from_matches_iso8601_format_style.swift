// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_matches_iso8601_format_style(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    r.record("formatter", f.string(from: date))
    r.record("formatStyle", date.ISO8601Format())
}
