// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_ordinal_day_padding(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withDay, .withDashSeparatorInDate]
    r.record("oneDigit", f.string(from: Date(timeIntervalSinceReferenceDate: 473688000)))  // 2016-01-05T12:00:00Z
    r.record("twoDigits", f.string(from: Date(timeIntervalSinceReferenceDate: 477144000)))  // 2016-02-14T12:00:00Z
}
