// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_replacing_word_boundary_agreement_other(_ r: Recorder) {
    let base = "[[mnop]]"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    for (receiverName, receiver) in [("holds", base[at(1)..<at(7)]), ("equals", base[at(3)..<at(6)])] {
        for anchored in [false, true] {
            var option: String.CompareOptions = [.regularExpression, .caseInsensitive]
            if anchored { option.insert(.anchored) }
            for (name, pattern) in [("before", "\\bNOP"), ("notBefore", "\\BNOP"), ("after", "NOP\\b")] {
                let key = "\(receiverName) \(anchored) \(name)"
                let range = at(3)..<at(6)
                r.record(key + " search", off(receiver.range(of: pattern, options: option, range: range, locale: nil)))
                r.record(key + " replace", receiver.replacingOccurrences(of: pattern, with: "{$0}", options: option, range: range))
            }
        }
    }
}
