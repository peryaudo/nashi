// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe copy_is_independent, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_copy_is_independent_other_settings(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let before = f.formatOptions
    let copy = f.copy() as? ISO8601DateFormatter
    copy?.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    copy?.timeZone = TimeZone(identifier: "America/Phoenix")!
    r.record("originalOptionsKept", f.formatOptions == before)
    r.record("originalZone", f.timeZone?.identifier)
    r.record("copyZone", copy?.timeZone?.identifier)
}
