// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_appending(_ r: Recorder) {
    let onString: (String) -> (Substring) -> String = String.appending(_:)
    let onSubstring: (Substring) -> (String) -> String = Substring.appending(_:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
