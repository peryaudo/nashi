// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_folding(_ r: Recorder) {
    let onString: (String) -> (String.CompareOptions, Locale?) -> String = String.folding(options:locale:)
    let onSubstring: (Substring) -> (String.CompareOptions, Locale?) -> String = Substring.folding(options:locale:)
    _ = (onString, onSubstring)
    let defaults: String = "a".folding(locale: nil)
    _ = defaults

    r.record("compiled", true)
}
