// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_ignored_when_text_has_offset(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("z", f.date(from: "2016-06-13T16:00:00Z")?.timeIntervalSinceReferenceDate)
    r.record("offset", f.date(from: "2016-06-13T11:00:00-05:00")?.timeIntervalSinceReferenceDate)
}
