// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_rangeOfCharacter(_ r: Recorder) {
    let onString: (String) -> (CharacterSet, String.CompareOptions, Range<String.Index>?) -> Range<String.Index>? = String.rangeOfCharacter(from:options:range:)
    let onSubstring: (Substring) -> (CharacterSet, String.CompareOptions, Range<String.Index>?) -> Range<String.Index>? = Substring.rangeOfCharacter(from:options:range:)
    _ = (onString, onSubstring)
    let defaults: Range<String.Index>? = "a".rangeOfCharacter(from: CharacterSet(charactersIn: "a"))
    _ = defaults

    r.record("compiled", true)
}
