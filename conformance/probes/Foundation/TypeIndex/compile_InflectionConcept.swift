// SPDX-License-Identifier: Apache-2.0
// Compile probe of InflectionConcept: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_InflectionConcept(_ r: Recorder) {
    let type: Any.Type = InflectionConcept.self
    _ = type
    r.record("compiled", true)
}
