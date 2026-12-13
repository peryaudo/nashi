// SPDX-License-Identifier: Apache-2.0
// Compile probe of Morphology.Pronoun through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Morphology_Pronoun_other(_ r: Recorder) {
    r.record("name", String(describing: Morphology.Pronoun.self))
}
