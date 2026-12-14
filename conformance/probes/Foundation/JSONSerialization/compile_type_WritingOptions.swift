// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.WritingOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_type_WritingOptions(_ r: Recorder) {
    let type: Any.Type = JSONSerialization.WritingOptions.self
    _ = type
    r.record("compiled", true)
}
