// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withFractionalSeconds_just_below_next_second, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_just_below_next_second_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415.9998)))  // 2019-11-05T08:30:15.9998Z
}
