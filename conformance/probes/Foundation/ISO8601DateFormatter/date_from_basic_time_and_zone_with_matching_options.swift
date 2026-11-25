// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_basic_time_and_zone_with_matching_options(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withTime, .withTimeZone]
    r.record("date", f.date(from: "160000Z")?.timeIntervalSinceReferenceDate)
}
