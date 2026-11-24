// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_padding(_ r: Recorder) {
    let onString: (String) -> (Int, Substring, Int) -> String = String.padding(toLength:withPad:startingAt:)
    let onSubstring: (Substring) -> (Int, String, Int) -> String = Substring.padding(toLength:withPad:startingAt:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
