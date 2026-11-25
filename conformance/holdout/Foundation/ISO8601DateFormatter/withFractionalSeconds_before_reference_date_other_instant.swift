// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withFractionalSeconds_before_reference_date, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_before_reference_date_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: -172800.25)))
}
