// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a34_age17_A7CE_to_FDCE(_ r: Recorder) {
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
    // Scalars whose age is 17.0 in DerivedAge.txt of Unicode 17.0 (swiftlang/swift,
    // utils/gen-unicode-data/Data/17/DerivedAge.txt), these ranges: U+A7CE to U+A7CF, U+A7D2, U+A7D4, U+A7F1, U+FBC3 to U+FBD2, U+FD90 to U+FD91, U+FDC8 to U+FDCE
    let ranges: [ClosedRange<UInt32>] = [0xA7CE...0xA7CF, 0xA7D2...0xA7D2, 0xA7D4...0xA7D4, 0xA7F1...0xA7F1, 0xFBC3...0xFBD2, 0xFD90...0xFD91, 0xFDC8...0xFDCE]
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
    // pairs: [a, b] for every two scalars a < b of these ranges where
    // fromu(a).compare(b as text, options: .caseInsensitive) is .orderedSame.
    var pairs: [[Int]] = []
    for (i, a) in scalars.enumerated() {
        let x = fromu(units16(a))
        for b in scalars[(i + 1)...] {
            let other = String(utf16CodeUnits: units16(b), count: units16(b).count)
            if x.compare(other, options: .caseInsensitive) == .orderedSame { pairs.append([Int(a), Int(b)]) }
        }
    }
    r.record("pairs", pairs)
}
