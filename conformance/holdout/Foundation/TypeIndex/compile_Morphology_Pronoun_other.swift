// SPDX-License-Identifier: Apache-2.0
// Compile probe of Morphology.Pronoun as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Morphology_Pronoun_other(_ r: Recorder) {
    let type: Any.Type = Morphology.Pronoun.self
    r.record("isType", type == type)
}
