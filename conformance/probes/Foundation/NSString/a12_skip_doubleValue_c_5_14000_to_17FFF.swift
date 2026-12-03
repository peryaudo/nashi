// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a12_skip_doubleValue_c_5_14000_to_17FFF(_ r: Recorder) {
    // For each scalar c from U+14000 to U+17FFF, every one of them: String(doubleValue) of c, "5", the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = []
    let after: [UInt16] = [0x35]
    func answer(_ c: Int) -> String {
        let u = before + [UInt16(0xD800 + ((c - 0x10000) >> 10)), UInt16(0xDC00 + ((c - 0x10000) & 0x3FF))] + after
        let s = NSString(characters: u, length: u.count)
        return String(s.doubleValue)
    }
    var runs: [[Any]] = []
    var first = 0x14000
    var current = answer(0x14000)
    for c in 0x14001...0x17FFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0x17FFF, current])
    r.record("runs", runs)
}
