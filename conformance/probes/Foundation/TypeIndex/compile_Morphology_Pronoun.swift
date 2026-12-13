// SPDX-License-Identifier: Apache-2.0
// Compile probe of Morphology.Pronoun: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Morphology_Pronoun(_ r: Recorder) {
    let type: Any.Type = Morphology.Pronoun.self
    _ = type
    r.record("compiled", true)
}
