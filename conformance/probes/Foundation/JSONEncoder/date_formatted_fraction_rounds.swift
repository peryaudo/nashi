// SPDX-License-Identifier: Apache-2.0
// formatted(_:) with a date whose fraction needs more than three digits: rounded or cut.
import Foundation
import ProbeKit

private func formatter(_ format: String) -> DateFormatter {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.calendar = Calendar(identifier: .gregorian)
    f.timeZone = TimeZone(secondsFromGMT: 0)
    f.dateFormat = format
    return f
}

private func encoded(_ seconds: Double, _ format: String) -> String? {
    let e = JSONEncoder()
    e.dateEncodingStrategy = .formatted(formatter(format))
    return (try? e.encode([Date(timeIntervalSince1970: seconds)])).flatMap { String(data: $0, encoding: .utf8) }
}

func probe_Foundation_JSONEncoder_date_formatted_fraction_rounds(_ r: Recorder) {
    r.record("carry", encoded(1.9996, "ss.SSS"))
    r.record("middle", encoded(2.5678, "ss.SSS"))
    r.record("lowDigits", encoded(3.1234, "ss.SS"))
}
