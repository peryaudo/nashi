// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_decomposedStringWithCompatibilityMapping(_ r: Recorder) {
    let onString: KeyPath<String, String> = \String.decomposedStringWithCompatibilityMapping
    let onSubstring: KeyPath<Substring, String> = \Substring.decomposedStringWithCompatibilityMapping
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
