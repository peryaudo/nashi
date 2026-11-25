// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_february_29_common_year, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_february_29_other_common_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("date", f.date(from: "2019-02-29T08:30:15Z")?.timeIntervalSinceReferenceDate)
}
