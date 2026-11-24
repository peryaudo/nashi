// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_removingPercentEncoding(_ r: Recorder) {
    let onString: KeyPath<String, String?> = \String.removingPercentEncoding
    let onSubstring: KeyPath<Substring, String?> = \Substring.removingPercentEncoding
    _ = (onString, onSubstring)

    r.record("compiled", true)
}
