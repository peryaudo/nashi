// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_enumerateLines(_ r: Recorder) {
    let onString: (String) -> (@escaping (String, inout Bool) -> Void) -> Void = String.enumerateLines(invoking:)
    let onSubstring: (Substring) -> (@escaping (String, inout Bool) -> Void) -> Void = Substring.enumerateLines(invoking:)
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
