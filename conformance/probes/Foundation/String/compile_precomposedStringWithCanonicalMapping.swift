// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_precomposedStringWithCanonicalMapping(_ r: Recorder) {
    let onString: KeyPath<String, String> = \String.precomposedStringWithCanonicalMapping
    let onSubstring: KeyPath<Substring, String> = \Substring.precomposedStringWithCanonicalMapping
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
