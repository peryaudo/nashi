// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_lossy_starter_mark_collapse(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        for (encodingName, encoding) in [("shiftJIS", String.Encoding.shiftJIS), ("japaneseEUC", .japaneseEUC)] {
            r.record("\(name) \(encodingName) lossy", bytes(s.data(using: encoding, allowLossyConversion: true)))
            r.record("\(name) \(encodingName) strict", bytes(s.data(using: encoding, allowLossyConversion: false)))
        }
    }
    // What precedes the starter, and the BMP starter. U+0E01 and U+2603 are in neither encoding.
    let starters: [(String, String, String)] = [
        ("encodableControl", "", "k"),
        ("thai", "", "\u{E01}"),
        ("snowman", "", "\u{2603}"),
        ("afterEmojiLetter", "\u{1F600}", "k"),
        ("afterEmojiKana", "\u{1F600}", "\u{30AB}"),
        ("afterIdeographThai", "\u{20BB7}", "\u{E01}"),
    ]
    let runs: [(String, String)] = [
        ("none", ""),
        ("one", "\u{3099}"),
        ("two", "\u{3099}\u{309A}"),
        ("four", "\u{309A}\u{3099}\u{309A}\u{3099}"),
    ]
    for (name, before, starter) in starters {
        for (runName, run) in runs {
            let key = name + " " + runName
            record(key + " string", before + starter + run + "z")
            // A slice starting at the BMP starter.
            let whole = "<" + before + starter + run + "z"
            let start = whole.unicodeScalars.index(whole.startIndex, offsetBy: 1 + before.unicodeScalars.count)
            record(key + " fromStarter", whole[start...])
            // A slice that also holds what precedes the starter.
            record(key + " fromBefore", whole[whole.unicodeScalars.index(after: whole.startIndex)...])
        }
    }
}
