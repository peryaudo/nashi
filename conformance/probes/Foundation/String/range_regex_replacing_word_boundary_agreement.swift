// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_replacing_word_boundary_agreement(_ r: Recorder) {
    // UTF-16: a 3, b 4, c 5, d 6. The range covers only bc, so a is before the range.
    let base = "qq-abcd-zz"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // a is inside the receiver for the first two and outside it for the last.
    let receivers: [(String, Substring)] = [
        ("string", base[...]),
        ("sliceHoldsContext", base[at(2)..<at(8)]),
        ("sliceEqualsRange", base[at(4)..<at(6)]),
    ]
    // No lookaround, so Swift Regex can compile every pattern.
    let patterns: [(String, String)] = [
        ("boundaryBefore", "\\bBC"), ("noBoundaryBefore", "\\BBC"),
        ("boundaryAfter", "BC\\b"), ("noBoundaryAfter", "BC\\B"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("unanchored", [.regularExpression, .caseInsensitive]),
        ("anchored", [.regularExpression, .caseInsensitive, .anchored]),
    ]
    for (receiverName, receiver) in receivers {
        for (optionName, option) in options {
            for (name, pattern) in patterns {
                let key = "\(receiverName) \(optionName) \(name)"
                let range = at(4)..<at(6)
                r.record(key + " search", off(receiver.range(of: pattern, options: option, range: range, locale: nil)))
                r.record(key + " replace", receiver.replacingOccurrences(of: pattern, with: "<$0>", options: option, range: range))
            }
        }
    }
}
