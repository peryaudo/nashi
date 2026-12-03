// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a11_capitalized_a_c_b_1C000_to_1FFFF(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    func answer(_ c: Int) -> Int { Int(ns("a" + sc(c) + "b").capitalized.utf16.last!) }
    // For each scalar c from U+1C000 to U+1FFFF: the last code unit of `capitalized` of "a", c, "b" (66 where c ends the word).
    // runs: [first, last, value] over the scalars of the block (surrogates left out), each run
    // a maximal stretch of consecutive scalars that gave the same value.
    var runs: [[Int]] = []
    for c in 0x1C000...0x1FFFF where !(0xD800...0xDFFF).contains(c) {
        let value = answer(c)
        if let last = runs.last, last[1] == c - 1 || (c == 0xE000 && last[1] == 0xD7FF), last[2] == value {
            runs[runs.count - 1][1] = c
        } else {
            runs.append([c, c, value])
        }
    }
    r.record("runs", runs)
}
