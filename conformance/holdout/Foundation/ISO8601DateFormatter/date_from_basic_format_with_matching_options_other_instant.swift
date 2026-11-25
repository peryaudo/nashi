// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_basic_format_with_matching_options, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_basic_format_with_matching_options_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withMonth, .withDay, .withTime, .withTimeZone]
    r.record("date", f.date(from: "20191105T083015Z")?.timeIntervalSinceReferenceDate)
}
