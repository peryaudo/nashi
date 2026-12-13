// SPDX-License-Identifier: Apache-2.0
// Compile probe of InflectionConcept through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_InflectionConcept_name(_ r: Recorder) {
    r.record("name", String(describing: InflectionConcept.self))
}
