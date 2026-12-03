// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a12_skip_integerValue_minus_c_6_10000_to_13FFF_h(_ r: Recorder) {
    // For each scalar c from U+10000 to U+13FFF, every one of them: integerValue of "-", c, "6", the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = [0x2D]
    let after: [UInt16] = [0x36]
    func answer(_ c: Int) -> Int {
        let u = before + [UInt16(0xD800 + ((c - 0x10000) >> 10)), UInt16(0xDC00 + ((c - 0x10000) & 0x3FF))] + after
        let s = NSString(characters: u, length: u.count)
        return Int(s.integerValue)
    }
    var runs: [[Any]] = []
    var first = 0x10000
    var current = answer(0x10000)
    for c in 0x10001...0x13FFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0x13FFF, current])
    r.record("runs", runs)
}
