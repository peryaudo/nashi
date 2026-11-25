// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_digits_past_milliseconds(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    r.record("below", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400.1234)))  // 2016-06-13T16:00:00.1234Z
    r.record("above", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400.1236)))  // 2016-06-13T16:00:00.1236Z
}
