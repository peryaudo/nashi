// SPDX-License-Identifier: Apache-2.0
// Compile probe of Morphology: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Morphology(_ r: Recorder) {
    let type: Any.Type = Morphology.self
    _ = type
    r.record("compiled", true)
}
