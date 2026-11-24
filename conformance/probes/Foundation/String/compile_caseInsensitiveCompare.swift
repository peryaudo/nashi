// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_caseInsensitiveCompare(_ r: Recorder) {
    let onString: (String) -> (Substring) -> ComparisonResult = String.caseInsensitiveCompare(_:)
    let onSubstring: (Substring) -> (String) -> ComparisonResult = Substring.caseInsensitiveCompare(_:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
