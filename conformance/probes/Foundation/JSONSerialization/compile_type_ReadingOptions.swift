// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.ReadingOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_type_ReadingOptions(_ r: Recorder) {
    let type: Any.Type = JSONSerialization.ReadingOptions.self
    _ = type
    r.record("compiled", true)
}
