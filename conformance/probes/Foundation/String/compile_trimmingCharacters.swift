// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_trimmingCharacters(_ r: Recorder) {
    let onString: (String) -> (CharacterSet) -> String = String.trimmingCharacters(in:)
    let onSubstring: (Substring) -> (CharacterSet) -> String = Substring.trimmingCharacters(in:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
