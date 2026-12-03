// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a19_whitespacesAndNewlines_c_18000_to_1BFFF(_ r: Recorder) {
    // For each scalar c from U+18000 to U+1BFFF, every one of them: whether rangeOfCharacter(from: .whitespacesAndNewlines) of c alone finds it (1 for found), the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = []
    let after: [UInt16] = []
    func answer(_ c: Int) -> Int {
        let u = before + [UInt16(0xD800 + ((c - 0x10000) >> 10)), UInt16(0xDC00 + ((c - 0x10000) & 0x3FF))] + after
        let s = NSString(characters: u, length: u.count)
        return (s.rangeOfCharacter(from: .whitespacesAndNewlines).location != NSNotFound ? 1 : 0)
    }
    var runs: [[Any]] = []
    var first = 0x18000
    var current = answer(0x18000)
    for c in 0x18001...0x1BFFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0x1BFFF, current])
    r.record("runs", runs)
}
