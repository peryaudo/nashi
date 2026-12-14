// SPDX-License-Identifier: Apache-2.0
// Compile probe for ReadingOptions.json5Allowed.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_ReadingOptions_json5Allowed(_ r: Recorder) {
    let option: JSONSerialization.ReadingOptions = .json5Allowed
    _ = option
    r.record("compiled", true)
}
