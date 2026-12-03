// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a19_whitespacesAndNewlines_c_D800_to_DFFF(_ r: Recorder) {
    // For each code unit c from U+D800 to U+DFFF, every one of them: whether rangeOfCharacter(from: .whitespacesAndNewlines) of c alone finds it (1 for found), the string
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
    var first = 0xD800
    var current = answer(0xD800)
    for c in 0xD801...0xDFFF {
        let value = answer(c)
        if value != current {
            runs.append([first, c - 1, current])
            first = c
            current = value
        }
    }
    runs.append([first, 0xDFFF, current])
    r.record("runs", runs)
}
