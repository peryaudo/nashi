// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_copy_original_change_leaves_copy(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let copy = f.copy() as? ISO8601DateFormatter
    f.formatOptions = [.withYear]
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("copyOptionsKept", copy.map { $0.formatOptions == [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate] })
    r.record("copyZone", copy?.timeZone?.identifier)
}
