// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_equal_same_instance(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let same = f
    r.record("equal", f == same)
}
