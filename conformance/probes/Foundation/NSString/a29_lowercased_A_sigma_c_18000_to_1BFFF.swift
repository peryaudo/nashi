// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a29_lowercased_A_sigma_c_18000_to_1BFFF(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    func answer(_ c: Int) -> Int { Int(Array(ns("\u{391}\u{3A3}" + sc(c)).lowercased.utf16)[1]) }
    // For each scalar c from U+18000 to U+1BFFF: the second code unit of `lowercased` of U+0391, U+03A3, c.
    // runs: [first, last, value] over the scalars of the block (surrogates left out), each run
    // a maximal stretch of consecutive scalars that gave the same value.
    var runs: [[Int]] = []
    for c in 0x18000...0x1BFFF where !(0xD800...0xDFFF).contains(c) {
        let value = answer(c)
        if let last = runs.last, last[1] == c - 1 || (c == 0xE000 && last[1] == 0xD7FF), last[2] == value {
            runs[runs.count - 1][1] = c
        } else {
            runs.append([c, c, value])
        }
    }
    r.record("runs", runs)
}
