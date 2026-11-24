// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_components_separatedBy_set(_ r: Recorder) {
    let onString: (String) -> (CharacterSet) -> [String] = String.components(separatedBy:)
    let onSubstring: (Substring) -> (CharacterSet) -> [String] = Substring.components(separatedBy:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
