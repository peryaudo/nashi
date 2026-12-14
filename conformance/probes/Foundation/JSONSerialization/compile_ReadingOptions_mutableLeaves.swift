// SPDX-License-Identifier: Apache-2.0
// Compile probe for ReadingOptions.mutableLeaves.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_ReadingOptions_mutableLeaves(_ r: Recorder) {
    let option: JSONSerialization.ReadingOptions = .mutableLeaves
    _ = option
    r.record("compiled", true)
}
