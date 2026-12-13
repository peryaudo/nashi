// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_both_ends_backwards(_ r: Recorder) {
    func run(_ name: String, _ whole: String, _ lower: Int, _ upper: Int) {
        let slice = whole.dropFirst(2)
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        let range = at(lower)..<at(upper)
        let sets: [(String, CharacterSet)] = [
            ("lowerPair", CharacterSet(charactersIn: "\u{1F680}")),
            ("upperPair", CharacterSet(charactersIn: "\u{1F681}")),
            ("others", CharacterSet(charactersIn: "t").inverted),
        ]
        for (key, set) in sets {
            r.record(name + " " + key, off(slice.rangeOfCharacter(from: set, options: [.backwards], range: range)))
        }
    }
    run("adjacent", "pqr\u{1F680}\u{1F681}st", 4, 6)
    run("separated", "pqr\u{1F680}mn\u{1F681}st", 4, 8)
}
