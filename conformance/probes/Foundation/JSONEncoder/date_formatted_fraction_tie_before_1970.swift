// SPDX-License-Identifier: Apache-2.0
// formatted(_:) with a fraction of exactly half a millisecond before 1970: which way the tie goes.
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

func probe_Foundation_JSONEncoder_date_formatted_fraction_tie_before_1970(_ r: Recorder) {
    r.record("tie", encoded(-1.0625, "yyyy-MM-dd HH:mm:ss.SSS"))
    r.record("tieCarry", encoded(-1.9995, "yyyy-MM-dd HH:mm:ss.SSS"))
}
