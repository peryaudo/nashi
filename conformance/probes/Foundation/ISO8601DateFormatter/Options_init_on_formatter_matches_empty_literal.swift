// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_on_formatter_matches_empty_literal(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    let zone = TimeZone(identifier: "GMT")!
    let made = ISO8601DateFormatter()
    made.timeZone = zone
    made.formatOptions = ISO8601DateFormatter.Options()
    let literal = ISO8601DateFormatter()
    literal.timeZone = zone
    literal.formatOptions = []
    r.record("sameText", made.string(from: date) == literal.string(from: date))
    r.record("sameOptions", made.formatOptions == literal.formatOptions)
}
