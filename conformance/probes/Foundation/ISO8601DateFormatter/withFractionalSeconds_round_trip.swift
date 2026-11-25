// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFractionalSeconds_round_trip(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let date = Date(timeIntervalSinceReferenceDate: 487526400.125)
    let text = f.string(from: date)
    r.record("text", text)
    r.record("back", f.date(from: text)?.timeIntervalSinceReferenceDate)
}
