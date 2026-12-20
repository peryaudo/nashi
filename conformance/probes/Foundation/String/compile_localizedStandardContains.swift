// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_localizedStandardContains(_ r: Recorder) {
    let onString: (String) -> (Substring) -> Bool = String.localizedStandardContains(_:)
    let onSubstring: (Substring) -> (String) -> Bool = Substring.localizedStandardContains(_:)
    _ = (onString, onSubstring)
    r.record("compiled", true)
}
