// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_ranges_variant(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "12:34:56"
    r.record("middle", text.replacingCharacters(in: ix(text, 3)..<ix(text, 5), with: "ab"))
    r.record("fromEnd", "xyz".replacingCharacters(in: "xyz".endIndex..., with: "?"))
    r.record("fromStart", "xyz".replacingCharacters(in: "xyz".startIndex..<"xyz".startIndex, with: ">"))
    r.record("tailOccurrences", "a.a.a.a".replacingOccurrences(of: "a", with: "bb", range: ix("a.a.a.a", 2)..<"a.a.a.a".endIndex))
}
