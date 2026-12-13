// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_hiragana_voicing_runs(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        for (encodingName, encoding) in [("shiftJIS", String.Encoding.shiftJIS), ("japaneseEUC", .japaneseEUC)] {
            r.record("\(name) \(encodingName) lossy", bytes(s.data(using: encoding, allowLossyConversion: true)))
            r.record("\(name) \(encodingName) strict", bytes(s.data(using: encoding, allowLossyConversion: false)))
        }
    }
    // KA composes with U+3099 only, HA with both marks, U with U+3099 into a kana that
    // JIS X 0208 lacks, A with neither. The last two bases are supplementary.
    let bases: [(String, String)] = [
        ("ka", "\u{304B}"), ("ha", "\u{306F}"), ("u", "\u{3046}"), ("a", "\u{3042}"),
        ("emoji", "\u{1F600}"), ("ideograph", "\u{20BB7}"),
    ]
    let runs: [(String, String)] = [
        ("voiced", "\u{3099}"),
        ("voicedTwice", "\u{3099}\u{3099}"),
        ("voicedSemivoiced", "\u{3099}\u{309A}"),
        ("semivoicedVoiced", "\u{309A}\u{3099}"),
        ("three", "\u{309A}\u{309A}\u{3099}"),
    ]
    for (baseName, base) in bases {
        for (runName, run) in runs {
            let key = baseName + " " + runName
            record(key + " string", base + run + "z")
            let whole = "<" + base + run + "z"
            let atBase = whole.unicodeScalars.index(after: whole.startIndex)
            record(key + " fromBase", whole[atBase...])
            record(key + " fromMark", whole[whole.unicodeScalars.index(after: atBase)...])
        }
    }
}
