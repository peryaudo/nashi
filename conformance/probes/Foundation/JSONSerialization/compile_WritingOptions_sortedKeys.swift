// SPDX-License-Identifier: Apache-2.0
// Compile probe for WritingOptions.sortedKeys.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_WritingOptions_sortedKeys(_ r: Recorder) {
    let option: JSONSerialization.WritingOptions = .sortedKeys
    _ = option
    r.record("compiled", true)
}
