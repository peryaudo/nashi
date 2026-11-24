// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_maximumLengthOfBytes(_ r: Recorder) {
    let onString: (String) -> (String.Encoding) -> Int = String.maximumLengthOfBytes(using:)
    let onSubstring: (Substring) -> (String.Encoding) -> Int = Substring.maximumLengthOfBytes(using:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
