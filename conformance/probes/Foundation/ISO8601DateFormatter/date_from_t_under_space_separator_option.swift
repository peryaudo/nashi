// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_t_under_space_separator_option(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withSpaceBetweenDateAndTime]
    r.record("date", f.date(from: "2016-06-13T16:00:00Z")?.timeIntervalSinceReferenceDate)
}
