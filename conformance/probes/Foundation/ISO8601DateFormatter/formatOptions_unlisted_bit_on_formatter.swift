// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_unlisted_bit_on_formatter(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    let plain = f.string(from: date)
    let options = ISO8601DateFormatter.Options(rawValue: f.formatOptions.rawValue | (1 << 20))
    f.formatOptions = options
    r.record("readsBack", f.formatOptions.rawValue == options.rawValue)
    r.record("sameTextAsWithoutBit", f.string(from: date) == plain)
}
