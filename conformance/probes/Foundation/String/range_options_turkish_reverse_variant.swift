// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_options_turkish_reverse_variant(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "iIi\u{130}"
    r.record("noLocale", off(text.range(of: "\u{130}", options: .caseInsensitive, locale: nil), text))
    r.record("turkish", off(text.range(of: "\u{130}", options: .caseInsensitive, locale: Locale(identifier: "tr_TR")), text))
    r.record("backwardsInsensitive", off("xAb ab AB".range(of: "aB", options: [.backwards, .caseInsensitive]), "xAb ab AB"))
    r.record("canonicalDecomposedNeedle", off("caf\u{E9}!".range(of: "e\u{301}"), "caf\u{E9}!"))
    r.record("canonicalLiteral", off("caf\u{E9}!".range(of: "e\u{301}", options: .literal), "caf\u{E9}!"))
    let tail = "go go go"
    r.record("tailRange", off(tail.range(of: "go", range: ix(tail, 1)..<tail.endIndex), tail))
}
