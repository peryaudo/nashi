// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_copy_is_independent(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let before = f.formatOptions
    let copy = f.copy() as? ISO8601DateFormatter
    copy?.formatOptions = [.withYear]
    copy?.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("originalOptionsKept", f.formatOptions == before)
    r.record("originalZone", f.timeZone?.identifier)
    r.record("copyZone", copy?.timeZone?.identifier)
}
