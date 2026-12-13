// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_hiragana_lossy_single_mark_composing_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        for (encodingName, encoding) in [("shiftJIS", String.Encoding.shiftJIS), ("japaneseEUC", .japaneseEUC)] {
            r.record("\(name) \(encodingName) lossy", bytes(s.data(using: encoding, allowLossyConversion: true)))
        }
    }
    let cases: [(String, String, String)] = [
        ("ko voiced", "\u{3053}", "\u{3099}"),
        ("hu voiced", "\u{3075}", "\u{3099}"),
        ("hu semivoiced", "\u{3075}", "\u{309A}"),
        ("snail voiced", "\u{1F40C}", "\u{3099}"),
        ("snail semivoiced", "\u{1F40C}", "\u{309A}"),
    ]
    for (key, base, mark) in cases {
        record(key + " string", "m" + base + mark)
        let whole = "[[" + base + mark + "7"
        let atBase = whole.unicodeScalars.index(whole.startIndex, offsetBy: 2)
        record(key + " fromBase", whole[atBase...])
        record(key + " fromMark", whole[whole.unicodeScalars.index(after: atBase)...])
    }
}
