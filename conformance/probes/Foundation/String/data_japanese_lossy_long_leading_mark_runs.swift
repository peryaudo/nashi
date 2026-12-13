// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_lossy_long_leading_mark_runs(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        r.record(name + " scalarCount", s.unicodeScalars.count)
        r.record(name + " shiftJIS", bytes(s.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " japaneseEUC", bytes(s.data(using: .japaneseEUC, allowLossyConversion: true)))
    }
    // Run lengths 4, 5, 7 and 12 keep "always two", "one per two marks" and "one per mark" apart.
    let runs: [(String, String)] = [
        ("four", String(repeating: "\u{3099}", count: 4)),
        ("fiveMixed", "\u{3099}\u{309A}\u{3099}\u{309A}\u{3099}"),
        ("seven", String(repeating: "\u{309A}", count: 7)),
        ("twelve", String(repeating: "\u{3099}", count: 12)),
    ]
    for (name, run) in runs {
        for (suffixName, suffix) in [("bare", ""), ("suffixed", "ab")] {
            let key = name + " " + suffixName
            // A String that itself starts with the marks.
            record(key + " string", run + suffix)
            // A slice starting at the first scalar of the marks' base.
            let based = "<k" + run + suffix
            record(key + " fromBase", based[based.unicodeScalars.index(after: based.startIndex)...])
            // A slice starting immediately after the removed starter.
            let start = based.unicodeScalars.index(based.startIndex, offsetBy: 2)
            record(key + " afterStarter", based[start...])
        }
    }
}
