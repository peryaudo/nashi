// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_class_range_other(_ r: Recorder) {
    // UTF-16: k 3, U+0303 4, r 5, m 6. Every search starts at the mark, inside k's grapheme.
    let base = "zz-k\u{303}rm--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let decomposed = "[c-n\u{303}]"
    let precomposed = "[c-\u{F1}]"
    let plain: String.CompareOptions = [.regularExpression, .caseInsensitive]
    let steps: [(String, String)] = [
        ("decomposedAlone", decomposed),
        ("precomposed", precomposed),
        ("decomposedAfter", decomposed),
    ]
    for (name, pattern) in steps {
        let found = slice.range(of: pattern, options: plain, range: at(4)..<at(7), locale: nil)
        r.record("\(name) unanchored", off(found))
        let prefix = slice.range(of: pattern, options: plain.union(.anchored), range: at(4)..<at(7), locale: nil)
        r.record("\(name) anchored", off(prefix))
    }
}
