// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_no_fraction_under_fractional_option, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_no_fraction_under_fractional_option_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    r.record("date", f.date(from: "2019-11-05T08:30:15Z")?.timeIntervalSinceReferenceDate)
}
