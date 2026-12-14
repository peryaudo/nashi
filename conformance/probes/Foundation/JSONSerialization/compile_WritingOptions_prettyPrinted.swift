// SPDX-License-Identifier: Apache-2.0
// Compile probe for WritingOptions.prettyPrinted.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_WritingOptions_prettyPrinted(_ r: Recorder) {
    let option: JSONSerialization.WritingOptions = .prettyPrinted
    _ = option
    r.record("compiled", true)
}
