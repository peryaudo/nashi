// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe timeZone_daylight_saving_northern, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_daylight_saving_southern(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Australia/Sydney")!
    r.record("summer", f.string(from: Date(timeIntervalSinceReferenceDate: 569246400)))  // 2019-01-15T12:00:00Z
    r.record("winter", f.string(from: Date(timeIntervalSinceReferenceDate: 583934400)))  // 2019-07-04T12:00:00Z
}
