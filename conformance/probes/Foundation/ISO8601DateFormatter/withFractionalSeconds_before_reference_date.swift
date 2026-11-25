// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_before_reference_date(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: -86399.75)))
}
