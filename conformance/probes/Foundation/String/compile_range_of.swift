// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_range_of(_ r: Recorder) {
    let onString: (String) -> (Substring, String.CompareOptions, Range<String.Index>?, Locale?) -> Range<String.Index>? = String.range(of:options:range:locale:)
    let onSubstring: (Substring) -> (String, String.CompareOptions, Range<String.Index>?, Locale?) -> Range<String.Index>? = Substring.range(of:options:range:locale:)
    _ = (onString, onSubstring)
    let defaults: Range<String.Index>? = "a".range(of: "a")
    _ = defaults

    r.record("compiled", true)
}
