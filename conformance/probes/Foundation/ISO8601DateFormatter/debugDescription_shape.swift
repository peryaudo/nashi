// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_debugDescription_shape(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let text = f.debugDescription
    r.record("startsWithAngleBracket", text.hasPrefix("<"))
    r.record("endsWithAngleBracket", text.hasSuffix(">"))
    r.record("namesISO8601DateFormatter", text.contains("ISO8601DateFormatter"))
    r.record("namesTimeZone", text.contains(f.timeZone.identifier))
}
