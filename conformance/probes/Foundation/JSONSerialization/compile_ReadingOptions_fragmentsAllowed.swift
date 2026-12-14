// SPDX-License-Identifier: Apache-2.0
// Compile probe for ReadingOptions.fragmentsAllowed.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_ReadingOptions_fragmentsAllowed(_ r: Recorder) {
    let option: JSONSerialization.ReadingOptions = .fragmentsAllowed
    _ = option
    r.record("compiled", true)
}
