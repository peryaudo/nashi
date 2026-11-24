// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_applyingTransform(_ r: Recorder) {
    let onString: (String) -> (StringTransform, Bool) -> String? = String.applyingTransform(_:reverse:)
    let onSubstring: (Substring) -> (StringTransform, Bool) -> String? = Substring.applyingTransform(_:reverse:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
