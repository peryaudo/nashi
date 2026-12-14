// SPDX-License-Identifier: Apache-2.0
// Compile probe for WritingOptions.withoutEscapingSlashes.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_WritingOptions_withoutEscapingSlashes(_ r: Recorder) {
    let option: JSONSerialization.WritingOptions = .withoutEscapingSlashes
    _ = option
    r.record("compiled", true)
}
