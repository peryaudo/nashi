// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a38_age16_897_to_1378C(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func cased(_ s: String, _ own: [UInt16]) -> Any { Array(s.utf16) == own ? "same" : s.utf16.map { Int($0) } }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // Scalars whose age is 16.0 in DerivedAge.txt of Unicode 17.0 (swiftlang/swift,
    // utils/gen-unicode-data/Data/17/DerivedAge.txt), these ranges: U+897, U+1B4E to U+1B4F, U+1B7F, U+1C89 to U+1C8A, U+2427 to U+2429, U+31E4 to U+31E5, U+A7CB to U+A7CD, U+A7DA to U+A7DC, U+105C0 to U+105F3, U+10D40 to U+10D65, U+10D69 to U+10D85, U+10D8E to U+10D8F, U+10EC2 to U+10EC4, U+10EFC, U+11380 to U+11389, U+1138B, U+1138E, U+11390 to U+113B5, U+113B7 to U+113C0, U+113C2, U+113C5, U+113C7 to U+113CA, U+113CC to U+113D5, U+113D7 to U+113D8, U+113E1 to U+113E2, U+116D0 to U+116E3, U+11BC0 to U+11BE1, U+11BF0 to U+11BF9, U+11F5A, U+13460 to U+1378C
    let ranges: [ClosedRange<UInt32>] = [0x897...0x897, 0x1B4E...0x1B4F, 0x1B7F...0x1B7F, 0x1C89...0x1C8A, 0x2427...0x2429, 0x31E4...0x31E5, 0xA7CB...0xA7CD, 0xA7DA...0xA7DC, 0x105C0...0x105F3, 0x10D40...0x10D65, 0x10D69...0x10D85, 0x10D8E...0x10D8F, 0x10EC2...0x10EC4, 0x10EFC...0x10EFC, 0x11380...0x11389, 0x1138B...0x1138B, 0x1138E...0x1138E, 0x11390...0x113B5, 0x113B7...0x113C0, 0x113C2...0x113C2, 0x113C5...0x113C5, 0x113C7...0x113CA, 0x113CC...0x113D5, 0x113D7...0x113D8, 0x113E1...0x113E2, 0x116D0...0x116E3, 0x11BC0...0x11BE1, 0x11BF0...0x11BF9, 0x11F5A...0x11F5A, 0x13460...0x1378C]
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
        let value: [Any] = [
            cased(x.lowercased, own), cased(x.uppercased, own), cased(x.capitalized, own),
            cased(fromu(own + own).capitalized, own + own),
            rng(x.rangeOfCharacter(from: .letters)),
            rng(x.rangeOfCharacter(from: .decimalDigits)),
            rng(x.rangeOfCharacter(from: .whitespaces)),
            x.compare(x.lowercased, options: .caseInsensitive).rawValue,
            x.compare(x.uppercased, options: .caseInsensitive).rawValue,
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
    // pairs: [a, b] for every scalar a of these ranges that a case member changes and every other
    // scalar b of these ranges where fromu(a).compare(b as text, options: .caseInsensitive) is .orderedSame.
    var pairs: [[Int]] = []
    for a in scalars {
        let own = units16(a)
        let x = fromu(own)
        if x.lowercased.utf16.elementsEqual(own) && x.uppercased.utf16.elementsEqual(own) { continue }
        for b in scalars where b != a {
            let other = String(utf16CodeUnits: units16(b), count: units16(b).count)
            if x.compare(other, options: .caseInsensitive) == .orderedSame { pairs.append([Int(a), Int(b)]) }
        }
    }
    r.record("pairs", pairs)
}
