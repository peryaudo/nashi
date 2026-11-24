// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_components_separatedBy_string(_ r: Recorder) {
    let onString: (String) -> (Substring) -> [String] = String.components(separatedBy:)
    let onSubstring: (Substring) -> (String) -> [String] = Substring.components(separatedBy:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
