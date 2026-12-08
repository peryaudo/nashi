// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a35_age17_composed_sequences_z_c_z_h(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // Every scalar whose age is 17.0 in DerivedAge.txt of Unicode 17.0 (swiftlang/swift,
    // utils/gen-unicode-data/Data/17/DerivedAge.txt), 4803 in all:
    let ranges: [ClosedRange<UInt32>] = [0x88F...0x88F, 0xC5C...0xC5C, 0xCDC...0xCDC,
        0x1ACF...0x1ADD, 0x1AE0...0x1AEB, 0x20C1...0x20C1, 0x2B96...0x2B96, 0xA7CE...0xA7CF,
        0xA7D2...0xA7D2, 0xA7D4...0xA7D4, 0xA7F1...0xA7F1, 0xFBC3...0xFBD2, 0xFD90...0xFD91,
        0xFDC8...0xFDCE, 0x10940...0x10959, 0x10EC5...0x10EC7, 0x10ED0...0x10ED8,
        0x10EFA...0x10EFB, 0x11B60...0x11B67, 0x11DB0...0x11DDB, 0x11DE0...0x11DE9,
        0x16EA0...0x16EB8, 0x16EBB...0x16ED3, 0x16FF2...0x16FF6, 0x187F8...0x187FF,
        0x18D09...0x18D1E, 0x18D80...0x18DF2, 0x1CCFA...0x1CCFC, 0x1CEBA...0x1CED0,
        0x1CEE0...0x1CEF0, 0x1E6C0...0x1E6DE, 0x1E6E0...0x1E6F5, 0x1E6FE...0x1E6FF,
        0x1F6D8...0x1F6D8, 0x1F777...0x1F77A, 0x1F8D0...0x1F8D8, 0x1FA54...0x1FA57,
        0x1FA8A...0x1FA8A, 0x1FA8E...0x1FA8E, 0x1FAC8...0x1FAC8, 0x1FACD...0x1FACD,
        0x1FAEA...0x1FAEA, 0x1FAEF...0x1FAEF, 0x1FBFA...0x1FBFA, 0x2B73A...0x2B73F,
        0x2CEA2...0x2CEAD, 0x323B0...0x33479]
    // For each scalar c: rangeOfComposedCharacterSequences(for: NSRange(location: 1, length: 1)) of "z", c, "z".
    // runs: [first, last, value], each a maximal stretch of consecutive scalars with one value.
    var runs: [[Any]] = []
    var lastKey = ""
    var lastScalar: UInt32 = 0
    for c in ranges.flatMap({ Array($0) }) {
        let u = units16(c)
        let value = rng(fromu([0x7A] + u + [0x7A]).rangeOfComposedCharacterSequences(for: NSRange(location: 1, length: 1)))
        let key = "\(value)"
        if !runs.isEmpty, c == lastScalar + 1, key == lastKey {
            runs[runs.count - 1][1] = Int(c)
        } else {
            runs.append([Int(c), Int(c), value])
        }
        lastKey = key
        lastScalar = c
    }
    r.record("runs", runs)
}
