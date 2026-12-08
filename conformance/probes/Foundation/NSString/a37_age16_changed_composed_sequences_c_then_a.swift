// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a37_age16_changed_composed_sequences_c_then_a(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // Every scalar of age 16.0 or earlier (DerivedAge.txt of Unicode 17.0) for which Data/16 and
    // Data/17 of swiftlang/swift (utils/gen-unicode-data) differ in UnicodeData.txt, SpecialCasing.txt,
    // CaseFolding.txt or DerivedCoreProperties.txt: 696 scalars in all:
    let ranges: [ClosedRange<UInt32>] = [0x295...0x295, 0x1000...0x102A, 0x1039...0x1039, 0x103F...0x103F, 0x1050...0x1055,
        0x105A...0x105D, 0x1061...0x1061, 0x1065...0x1066, 0x106E...0x1070, 0x1075...0x1081,
        0x108E...0x108E, 0x1780...0x17B3, 0x17D2...0x17D2, 0x1A20...0x1A54, 0x1A60...0x1A60,
        0x1B0B...0x1B0C, 0x1B13...0x1B33, 0x1B44...0x1B4C, 0x1B83...0x1BA0, 0x1BAB...0x1BAB,
        0x1BAE...0x1BAF, 0x1BBB...0x1BBD, 0xA7D3...0xA7D3, 0xA7D5...0xA7D5, 0xA989...0xA98B,
        0xA98F...0xA9B2, 0xA9C0...0xA9C0, 0xA9E0...0xA9E4, 0xA9E7...0xA9EF, 0xA9FA...0xA9FE,
        0xAA60...0xAA6F, 0xAA71...0xAA73, 0xAA7A...0xAA7A, 0xAA7E...0xAA7F, 0xAAE0...0xAAEA,
        0xAAF6...0xAAF6, 0xABC0...0xABDA, 0x10A00...0x10A00, 0x10A10...0x10A13,
        0x10A15...0x10A17, 0x10A19...0x10A35, 0x10A3F...0x10A3F, 0x11103...0x11126,
        0x11133...0x11133, 0x11144...0x11144, 0x11147...0x11147, 0x11380...0x11389,
        0x1138B...0x1138B, 0x1138E...0x1138E, 0x11390...0x113B5, 0x113D0...0x113D0,
        0x11900...0x11906, 0x11909...0x11909, 0x1190C...0x11913, 0x11915...0x11916,
        0x11918...0x1192F, 0x1193E...0x1193E, 0x11A00...0x11A00, 0x11A0B...0x11A32,
        0x11A47...0x11A47, 0x11A50...0x11A50, 0x11A5C...0x11A83, 0x11A99...0x11A99,
        0x11F04...0x11F10, 0x11F12...0x11F33, 0x11F42...0x11F42, 0x12038...0x12039,
        0x12079...0x12079, 0x12226...0x12226, 0x1222B...0x1222B, 0x1230B...0x1230B,
        0x1230D...0x1230D, 0x12399...0x12399]
    // For each scalar c: rangeOfComposedCharacterSequences(for: NSRange(location: 0, length: 1)) of c, "a".
    // runs: [first, last, value], each a maximal stretch of consecutive scalars with one value.
    var runs: [[Any]] = []
    var lastKey = ""
    var lastScalar: UInt32 = 0
    for c in ranges.flatMap({ Array($0) }) {
        let u = units16(c)
        let value = rng(fromu(u + [0x61]).rangeOfComposedCharacterSequences(for: NSRange(location: 0, length: 1)))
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
