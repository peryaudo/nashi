// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_replacingOccurrences(_ r: Recorder) {
    let onString: (String) -> (Substring, String, String.CompareOptions, Range<String.Index>?) -> String = String.replacingOccurrences(of:with:options:range:)
    let onSubstring: (Substring) -> (String, Substring, String.CompareOptions, Range<String.Index>?) -> String = Substring.replacingOccurrences(of:with:options:range:)
    _ = (onString, onSubstring)
    let defaults: String = "a".replacingOccurrences(of: "a", with: "b")
    _ = defaults

    r.record("compiled", true)
}
