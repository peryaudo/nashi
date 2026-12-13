// SPDX-License-Identifier: Apache-2.0
// Compile probe of ParseStrategy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ParseStrategy(_ r: Recorder) {
    let type: Any.Type = (any ParseStrategy).self
    _ = type
    r.record("compiled", true)
}
