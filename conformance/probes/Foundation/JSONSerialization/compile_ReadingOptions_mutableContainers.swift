// SPDX-License-Identifier: Apache-2.0
// Compile probe for ReadingOptions.mutableContainers.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_ReadingOptions_mutableContainers(_ r: Recorder) {
    let option: JSONSerialization.ReadingOptions = .mutableContainers
    _ = option
    r.record("compiled", true)
}
