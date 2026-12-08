// SPDX-License-Identifier: Apache-2.0
// T2: description of a set of one one-character string, for every code unit from U+0000 to U+001F, as code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t2_quoting_00_1f(_ r: Recorder) {
    var table: [String: [Int]] = [:]
    for u in UInt16(0)...UInt16(31) {
        let d = NSSet(array: [NSString(characters: [u], length: 1)]).description
        table[String(format: "U+%04X", Int(u))] = units(d)
    }
    r.record("table", table)
}
