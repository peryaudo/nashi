// SPDX-License-Identifier: Apache-2.0
// The formatter read back from the strategy is the object that was assigned.
import Foundation
import ProbeKit

private func formatter(_ format: String, _ seconds: Int = 0) -> DateFormatter {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.calendar = Calendar(identifier: .gregorian)
    f.timeZone = TimeZone(secondsFromGMT: seconds)
    f.dateFormat = format
    return f
}

func probe_Foundation_JSONEncoder_date_read_back_formatter(_ r: Recorder) {
    let f = formatter("yyyy")
    let e = JSONEncoder()
    e.dateEncodingStrategy = .formatted(f)
    var same = false
    if case .formatted(let g) = e.dateEncodingStrategy { same = f === g }
    r.record("same", same)
}
