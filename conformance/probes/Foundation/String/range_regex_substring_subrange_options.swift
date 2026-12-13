// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_substring_subrange_options(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let base = "xxABC abc ABC abc"
    let sub = base[base.index(base.startIndex, offsetBy: 2)...]
    let lo = sub.index(sub.startIndex, offsetBy: 4)
    let hi = sub.index(sub.startIndex, offsetBy: 11)
    let sr = lo..<hi
    r.record("plain", off(sub.range(of: "[a-z]+", options: .regularExpression, range: sr), base))
    r.record("ci", off(sub.range(of: "[a-z]+", options: [.regularExpression, .caseInsensitive], range: sr), base))
    r.record("anchoredHit", off(sub.range(of: "[a-z]+", options: [.regularExpression, .anchored], range: sr), base))
    r.record("anchoredMiss", off(sub.range(of: "[A-Z]+", options: [.regularExpression, .anchored], range: sr), base))
    r.record("anchoredCI", off(sub.range(of: "[a-z]+", options: [.regularExpression, .anchored, .caseInsensitive], range: sr), base))
    r.record("anchoredCISpace", off(sub.range(of: "[a-z]+", options: [.regularExpression, .anchored, .caseInsensitive], range: sub.index(sub.startIndex, offsetBy: 3)..<hi), base))
    r.record("caret", off(sub.range(of: "^a", options: .regularExpression, range: sr), base))
    r.record("dollar", off(sub.range(of: "c$", options: .regularExpression, range: sr), base))
    r.record("noRegexCI", off(sub.range(of: "abc", options: .caseInsensitive, range: sr), base))
    r.record("noRegexAnchoredCI", off(sub.range(of: "ABC", options: [.anchored, .caseInsensitive], range: sr), base))
}
