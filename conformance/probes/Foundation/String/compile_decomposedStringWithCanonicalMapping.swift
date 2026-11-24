// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_decomposedStringWithCanonicalMapping(_ r: Recorder) {
    let onString: KeyPath<String, String> = \String.decomposedStringWithCanonicalMapping
    let onSubstring: KeyPath<Substring, String> = \Substring.decomposedStringWithCanonicalMapping
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
