// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_canBeConverted(_ r: Recorder) {
    let onString: (String) -> (String.Encoding) -> Bool = String.canBeConverted(to:)
    let onSubstring: (Substring) -> (String.Encoding) -> Bool = Substring.canBeConverted(to:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
