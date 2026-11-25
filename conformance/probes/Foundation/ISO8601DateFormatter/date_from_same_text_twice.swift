// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_same_text_twice(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    let first = f.date(from: "2016-06-13T16:00:00Z")
    let second = f.date(from: "2016-06-13T16:00:00Z")
    r.record("first", first?.timeIntervalSinceReferenceDate)
    r.record("equal", first == second)
}
