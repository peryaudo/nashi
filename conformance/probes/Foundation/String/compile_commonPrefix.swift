// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_commonPrefix(_ r: Recorder) {
    let onString: (String) -> (Substring, String.CompareOptions) -> String = String.commonPrefix(with:options:)
    let onSubstring: (Substring) -> (String, String.CompareOptions) -> String = Substring.commonPrefix(with:options:)
    _ = (onString, onSubstring)
    let defaults: String = "ab".commonPrefix(with: "ac")
    _ = defaults

    r.record("compiled", true)
}
