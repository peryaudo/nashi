// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_japanese_lossy_mark_boundaries(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func record<S: StringProtocol>(_ name: String, _ s: S) {
        r.record(name + " scalars", s.unicodeScalars.map { String($0.value, radix: 16) })
        r.record(name + " shiftJIS lossy", bytes(s.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " shiftJIS strict", bytes(s.data(using: .shiftJIS, allowLossyConversion: false)))
        r.record(name + " japaneseEUC lossy", bytes(s.data(using: .japaneseEUC, allowLossyConversion: true)))
    }
    // A supplementary base followed by a combining voicing mark.
    record("emojiVoiced", "\u{1F600}\u{3099}")
    record("ideographSemivoiced", "\u{20BB7}\u{309A}a")
    // Nonempty slices whose first scalar is a voicing mark.
    for (name, whole) in [
        ("runAfterLetter", "k\u{3099}\u{309A}\u{3099}ab"),
        ("runAfterKana", "\u{30AB}\u{3099}\u{3099}z"),
        ("runAfterSupplementary", "\u{1F600}\u{309A}\u{309A}y"),
        ("runOnly", "w\u{3099}\u{3099}"),
    ] {
        let start = whole.unicodeScalars.index(after: whole.unicodeScalars.startIndex)
        record(name, whole[start...])
    }
}
