// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a19_whitespacesAndNewlines_c_x_E000_to_FFFF_h(_ r: Recorder) {
    // For each code unit c from U+E000 to U+FFFF, every one of them: whether rangeOfCharacter(from: .whitespacesAndNewlines) of c, "x" finds anything (1 for found), the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = []
    let after: [UInt16] = [0x78]
    func answer(_ c: Int) -> Int {
        let u = before + [UInt16(c)] + after
        let s = NSString(characters: u, length: u.count)
        return (s.rangeOfCharacter(from: .whitespacesAndNewlines).location != NSNotFound ? 1 : 0)
    }
    var runs: [[Any]] = []
    var first = 0xE000
    var current = answer(0xE000)
    for c in 0xE001...0xFFFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0xFFFF, current])
    r.record("runs", runs)
}
