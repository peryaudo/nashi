// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a37_age16_changed_case_sets(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    // A case result: "same" when its code units are those of the receiver, else the code units.
    func cased(_ s: String, _ own: [UInt16]) -> Any { Array(s.utf16) == own ? "same" : s.utf16.map { Int($0) } }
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
    let scalars = ranges.flatMap { Array($0) }
    // For each scalar c, with x the receiver of c alone:
    // [lowercased(x), uppercased(x), capitalized(x), capitalized(c c),
    //  rangeOfCharacter(from: .letters), (from: .decimalDigits), (from: .whitespaces) of x,
    //  x.compare(lowercased(x), options: .caseInsensitive).rawValue,
    //  x.compare(uppercased(x), options: .caseInsensitive).rawValue]
    // runs: [first, last, value], each a maximal stretch of consecutive scalars with one value.
    var runs: [[Any]] = []
    var lastKey = ""
    var lastScalar: UInt32 = 0
    for c in scalars {
        let own = units16(c)
        let x = fromu(own)
        let lower = x.lowercased
        let upper = x.uppercased
        let value: [Any] = [
            cased(lower, own), cased(upper, own), cased(x.capitalized, own),
            cased(fromu(own + own).capitalized, own + own),
            rng(x.rangeOfCharacter(from: .letters)),
            rng(x.rangeOfCharacter(from: .decimalDigits)),
            rng(x.rangeOfCharacter(from: .whitespaces)),
            x.compare(lower, options: .caseInsensitive).rawValue,
            x.compare(upper, options: .caseInsensitive).rawValue,
        ]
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
    // pairs: [a, b] for every two of U+0295, U+A7D2 to U+A7D5 (a < b) where
    // fromu(a).compare(b as text, options: .caseInsensitive) is .orderedSame.
    let group: [UInt32] = [0x295, 0xA7D2, 0xA7D3, 0xA7D4, 0xA7D5]
    var pairs: [[Int]] = []
    for (i, a) in group.enumerated() {
        let x = fromu(units16(a))
        for b in group[(i + 1)...] {
            let other = String(utf16CodeUnits: units16(b), count: units16(b).count)
            if x.compare(other, options: .caseInsensitive) == .orderedSame { pairs.append([Int(a), Int(b)]) }
        }
    }
    r.record("pairs", pairs)
}
