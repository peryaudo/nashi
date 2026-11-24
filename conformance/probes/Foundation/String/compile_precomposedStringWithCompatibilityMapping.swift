// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_precomposedStringWithCompatibilityMapping(_ r: Recorder) {
    let onString: KeyPath<String, String> = \String.precomposedStringWithCompatibilityMapping
    let onSubstring: KeyPath<Substring, String> = \Substring.precomposedStringWithCompatibilityMapping
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
