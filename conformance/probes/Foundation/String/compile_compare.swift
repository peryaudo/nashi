// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_compare(_ r: Recorder) {
    let onString: (String) -> (Substring, String.CompareOptions, Range<String.Index>?, Locale?) -> ComparisonResult = String.compare(_:options:range:locale:)
    let onSubstring: (Substring) -> (String, String.CompareOptions, Range<String.Index>?, Locale?) -> ComparisonResult = Substring.compare(_:options:range:locale:)
    _ = (onString, onSubstring)
    let defaults: ComparisonResult = "a".compare("b")
    _ = defaults

    r.record("compiled", true)
}
