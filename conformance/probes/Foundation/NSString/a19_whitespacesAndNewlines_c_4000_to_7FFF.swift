// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a19_whitespacesAndNewlines_c_4000_to_7FFF(_ r: Recorder) {
    // For each code unit c from U+4000 to U+7FFF, every one of them: whether rangeOfCharacter(from: .whitespacesAndNewlines) of c alone finds it (1 for found), the string
    // made with init(characters:length:) so that nothing is taken from its start before the
    // member reads it.
    // runs: [first, last, value], each a maximal stretch of consecutive values of c that gave
    // the same value.
    let before: [UInt16] = []
    let after: [UInt16] = []
    func answer(_ c: Int) -> Int {
        let u = before + [UInt16(c)] + after
        let s = NSString(characters: u, length: u.count)
        return (s.rangeOfCharacter(from: .whitespacesAndNewlines).location != NSNotFound ? 1 : 0)
    }
    var runs: [[Any]] = []
    var first = 0x4000
    var current = answer(0x4000)
    for c in 0x4001...0x7FFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0x7FFF, current])
    r.record("runs", runs)
}
