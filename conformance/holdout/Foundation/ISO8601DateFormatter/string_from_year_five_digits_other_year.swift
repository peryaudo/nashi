// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_year_five_digits, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_year_five_digits_other_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 568020241815)))  // 20000-11-05T08:30:15Z
}
