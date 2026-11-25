// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_hash_unchanged_by_setting_change(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let before = f.hashValue
    f.formatOptions = [.withYear]
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("unchanged", f.hashValue == before)
}
