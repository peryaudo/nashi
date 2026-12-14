// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d29_range_conversion_empty_at_end(_ r: Recorder) {
    let text = "a🙂e\u{301}"
    let value = AttributedString(text)
    let lower = text.index(text.startIndex, offsetBy: 3)
    let upper = text.index(lower, offsetBy: 0)
    let converted = Range(lower..<upper, in: value)
    r.record("text", converted.map { String(value[$0].characters) })
    let back = converted.flatMap { Range($0, in: text) }
    r.record("roundTrip", back == lower..<upper)
}
