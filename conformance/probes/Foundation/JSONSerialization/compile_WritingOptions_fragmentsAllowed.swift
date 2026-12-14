// SPDX-License-Identifier: Apache-2.0
// Compile probe for WritingOptions.fragmentsAllowed.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_WritingOptions_fragmentsAllowed(_ r: Recorder) {
    let option: JSONSerialization.WritingOptions = .fragmentsAllowed
    _ = option
    r.record("compiled", true)
}
