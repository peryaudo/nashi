// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_receiver_in_pair_other(_ r: Recorder) {
    func run(_ name: String, _ whole: String, _ upper: Int) {
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        let slice = whole[at(2)...]
        r.record(name + " receiverStart", slice.startIndex.utf16Offset(in: whole))
        let range = at(2)..<at(upper)
        let sets: [(String, CharacterSet)] = [
            ("lowerPair", CharacterSet(charactersIn: "\u{1D11E}")),
            ("upperPair", CharacterSet(charactersIn: "\u{1D122}")),
            ("others", CharacterSet(charactersIn: "z").inverted),
        ]
        for (key, set) in sets {
            r.record(
                name + " " + key,
                off(slice.rangeOfCharacter(from: set, options: [.anchored, .backwards], range: range)))
        }
    }
    run("adjacent", "h\u{1D11E}\u{1D122}vz", 4)
    run("separated", "h\u{1D11E}k\u{1D122}vz", 5)
}
