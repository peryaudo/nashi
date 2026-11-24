// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_capitalized(_ r: Recorder) {
    let onString: KeyPath<String, String> = \String.capitalized
    let onSubstring: KeyPath<Substring, String> = \Substring.capitalized
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
