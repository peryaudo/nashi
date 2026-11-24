// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_addingPercentEncoding(_ r: Recorder) {
    let onString: (String) -> (CharacterSet) -> String? = String.addingPercentEncoding(withAllowedCharacters:)
    let onSubstring: (Substring) -> (CharacterSet) -> String? = Substring.addingPercentEncoding(withAllowedCharacters:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
