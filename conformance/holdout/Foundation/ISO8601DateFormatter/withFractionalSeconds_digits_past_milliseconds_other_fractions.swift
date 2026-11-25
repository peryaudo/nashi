// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withFractionalSeconds_digits_past_milliseconds, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_digits_past_milliseconds_other_fractions(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    r.record("below", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415.4562)))  // 2019-11-05T08:30:15.4562Z
    r.record("above", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415.4568)))  // 2019-11-05T08:30:15.4568Z
}
