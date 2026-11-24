// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_lengthOfBytes(_ r: Recorder) {
    let onString: (String) -> (String.Encoding) -> Int = String.lengthOfBytes(using:)
    let onSubstring: (Substring) -> (String.Encoding) -> Int = Substring.lengthOfBytes(using:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
