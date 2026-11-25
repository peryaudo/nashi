// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_non_ascii_digits(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("date", f.date(from: "\u{0662}\u{0660}\u{0661}\u{0666}-\u{0660}\u{0666}-\u{0661}\u{0663}T\u{0661}\u{0666}:\u{0660}\u{0660}:\u{0660}\u{0660}Z")?.timeIntervalSinceReferenceDate)
}
