// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_substring_members(_ r: Recorder) {
    let _: (Substring, CharacterSet) -> String = { $0.trimmingCharacters(in: $1) }
    let _: (Substring, CharacterSet) -> [String] = { $0.components(separatedBy: $1) }
    let _: (Substring, CharacterSet) -> String? = { $0.addingPercentEncoding(withAllowedCharacters: $1) }
    let _: (Substring, CharacterSet, String.CompareOptions, Range<String.Index>) -> Range<String.Index>? = {
        $0.rangeOfCharacter(from: $1, options: $2, range: $3)
    }
    r.record("compiles", true)
}
