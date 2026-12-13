// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_length_cutoff(_ r: Recorder) {
    // A long result is summarized by its first 8 bytes, how many bytes shorter
    // than the input it is, and which characters follow those 8.
    func summary(_ result: String, _ length: Int) -> String {
        let s = result.unicodeScalars.map { $0.escaped(asASCII: true) }.joined()
        if s.utf8.count <= 16 { return s }
        let rest = String(Set(s.dropFirst(8)).sorted())
        return "\(s.prefix(8))|shorter=\(length - s.utf8.count)|rest=\(rest)"
    }
    let heads = ["a", "EN_us_", "iw_IL_", "EN_us@x="]
    for (i, head) in heads.enumerated() {
        var runs: [[String]] = [[], [], [], []]
        var previous = ["", "", "", ""]
        var starts = [257, 257, 257, 257]
        for length in 257...1000 {
            let s = head + String(repeating: "a", count: length - head.utf8.count)
            let now = [
                summary(Locale.canonicalIdentifier(from: s), length),
                summary(Locale.canonicalLanguageIdentifier(from: s), length),
                summary(NSLocale.canonicalLocaleIdentifier(from: s), length),
                summary(NSLocale.canonicalLanguageIdentifier(from: s), length)
            ]
            for j in 0..<4 {
                if length > 257 && now[j] != previous[j] {
                    runs[j].append("\(starts[j])...\(length - 1) \(previous[j])")
                    starts[j] = length
                }
                previous[j] = now[j]
            }
        }
        for j in 0..<4 {
            runs[j].append("\(starts[j])...1000 \(previous[j])")
            r.record("h\(i)-f\(j)", runs[j])
        }
    }
}
