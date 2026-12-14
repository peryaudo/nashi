// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_euc_spacing_voicing_slices(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ name: String, _ s: S) {
        r.record("\(name) protocol strict", bytes(s.data(using: .japaneseEUC)))
        r.record("\(name) protocol lossy", bytes(s.data(using: .japaneseEUC, allowLossyConversion: true)))
    }
    // U+309B is the spacing voiced mark, U+3099 the combining one. Each slice starts at U+309B.
    let tails: [(String, String)] = [
        ("spacingAlone", "\u{309B}ab"),
        ("spacingThenCombining", "\u{309B}\u{3099}ab"),
        ("spacingThenTwoCombining", "\u{309B}\u{3099}\u{3099}ab"),
        ("combiningControl", "\u{3099}ab"),
    ]
    for (name, tail) in tails {
        // The unit before the slice is a kana that composes with U+3099.
        let whole = "\u{30AB}" + tail
        let slice = whole[whole.unicodeScalars.index(after: whole.startIndex)...]
        let copy = String(slice)
        r.record("\(name) concrete strict", bytes(copy.data(using: .japaneseEUC)))
        r.record("\(name) concrete lossy", bytes(copy.data(using: .japaneseEUC, allowLossyConversion: true)))
        generic("\(name) slice", slice)
        generic("\(name) string", copy)
    }
}
