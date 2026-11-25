// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_debugDescription_matches_string_reflecting(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    r.record("equal", f.debugDescription == String(reflecting: f))
}
