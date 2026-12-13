// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_receiver_in_pair(_ r: Recorder) {
    func run(_ name: String, _ whole: String, _ upper: Int) {
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        // UTF-16 3 is the trailing surrogate of the lower pair.
        let slice = whole[at(3)...]
        r.record(name + " receiverStart", slice.startIndex.utf16Offset(in: whole))
        let range = at(3)..<at(upper)
        let sets: [(String, CharacterSet)] = [
            ("lowerPair", CharacterSet(charactersIn: "\u{1F680}")),
            ("upperPair", CharacterSet(charactersIn: "\u{1F681}")),
            ("others", CharacterSet(charactersIn: "t").inverted),
        ]
        for (key, set) in sets {
            r.record(
                name + " " + key,
                off(slice.rangeOfCharacter(from: set, options: [.anchored, .backwards], range: range)))
        }
    }
    run("adjacent", "pq\u{1F680}\u{1F681}st", 5)
    run("separated", "pq\u{1F680}mn\u{1F681}st", 7)
}
