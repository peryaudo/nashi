// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_hiragana_lossy_run_snail_voicedSemivoiced(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        for (encodingName, encoding) in [("shiftJIS", String.Encoding.shiftJIS), ("japaneseEUC", .japaneseEUC)] {
            r.record("\(name) \(encodingName) lossy", bytes(s.data(using: encoding, allowLossyConversion: true)))
        }
    }
    let bases: [(String, String)] = [
        ("snail", "\u{1F40C}"),
    ]
    let runs: [(String, String)] = [
        ("voicedSemivoiced", "\u{3099}\u{309A}"),
    ]
    for (baseName, base) in bases {
        for (runName, run) in runs {
            let key = baseName + " " + runName
            record(key + " string", "m" + base + run)
            let whole = "[[" + base + run + "7"
            let atBase = whole.unicodeScalars.index(whole.startIndex, offsetBy: 2)
            record(key + " fromBase", whole[atBase...])
            record(key + " fromMark", whole[whole.unicodeScalars.index(after: atBase)...])
        }
    }
}
