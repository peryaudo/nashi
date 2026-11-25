// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_lowercase_designators(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("t", f.date(from: "2016-06-13t16:00:00Z")?.timeIntervalSinceReferenceDate)
    r.record("z", f.date(from: "2016-06-13T16:00:00z")?.timeIntervalSinceReferenceDate)
}
