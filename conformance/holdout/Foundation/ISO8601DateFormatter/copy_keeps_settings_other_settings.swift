// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe copy_keeps_settings, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_copy_keeps_settings_other_settings(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let copy = f.copy() as? ISO8601DateFormatter
    let date = Date(timeIntervalSinceReferenceDate: 594635415.25)
    r.record("optionsEqual", copy.map { $0.formatOptions == f.formatOptions })
    r.record("zone", copy?.timeZone?.identifier)
    r.record("original", f.string(from: date))
    r.record("copy", copy?.string(from: date))
}
