// SPDX-License-Identifier: Apache-2.0
// T2: description of a set of one one-character string for U+0080, U+00A0, U+00FF, U+0100, U+2028, U+FFFD and U+1F600, as code units.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t2_quoting_beyond_ascii(_ r: Recorder) {
    let points: [(String, String)] = [("U+0080", "\u{80}"), ("U+00A0", "\u{a0}"), ("U+00FF", "\u{ff}"), ("U+0100", "\u{100}"), ("U+2028", "\u{2028}"), ("U+FFFD", "\u{fffd}"), ("U+1F600", "\u{1F600}")]
    var table: [String: [Int]] = [:]
    for (name, text) in points {
        table[name] = units(NSSet(array: [str(text)]).description)
    }
    r.record("table", table)
}
