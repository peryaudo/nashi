// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_fractional_seconds(_ r: Recorder) {
    let text = ISO8601DateFormatter.string(
        from: Date(timeIntervalSinceReferenceDate: 487526400.5),
        timeZone: TimeZone(identifier: "GMT")!,
        formatOptions: [.withInternetDateTime, .withFractionalSeconds])
    r.record("text", text)
}
