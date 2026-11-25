// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_leaves_formatOptions(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("optionsKept", f.formatOptions == [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate])
}
