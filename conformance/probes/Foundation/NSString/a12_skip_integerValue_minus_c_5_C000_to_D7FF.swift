// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a12_skip_integerValue_minus_c_5_C000_to_D7FF(_ r: Recorder) {
    // For each code unit c from U+C000 to U+D7FF, every one of them: integerValue of "-", c, "5", the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = [0x2D]
    let after: [UInt16] = [0x35]
    func answer(_ c: Int) -> Int {
        let u = before + [UInt16(c)] + after
        let s = NSString(characters: u, length: u.count)
        return Int(s.integerValue)
    }
    var runs: [[Any]] = []
    var first = 0xC000
    var current = answer(0xC000)
    for c in 0xC001...0xD7FF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0xD7FF, current])
    r.record("runs", runs)
}
