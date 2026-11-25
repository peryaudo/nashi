// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_daylight_saving_northern(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "America/New_York")!
    r.record("summer", f.string(from: Date(timeIntervalSinceReferenceDate: 489326400)))  // 2016-07-04T12:00:00Z
    r.record("winter", f.string(from: Date(timeIntervalSinceReferenceDate: 474552000)))  // 2016-01-15T12:00:00Z
}
