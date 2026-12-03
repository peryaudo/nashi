// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a12_skip_doubleValue_c_2_5_0000_to_3FFF_h(_ r: Recorder) {
    // For each code unit c from U+0000 to U+3FFF, every one of them: String(doubleValue) of c, "2.5", the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = []
    let after: [UInt16] = [0x32, 0x2E, 0x35]
    func answer(_ c: Int) -> String {
        let u = before + [UInt16(c)] + after
        let s = NSString(characters: u, length: u.count)
        return String(s.doubleValue)
    }
    var runs: [[Any]] = []
    var first = 0x0
    var current = answer(0x0)
    for c in 0x1...0x3FFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0x3FFF, current])
    r.record("runs", runs)
}
