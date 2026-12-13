// SPDX-License-Identifier: Apache-2.0
// Compile probe of PersonNameComponents: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PersonNameComponents(_ r: Recorder) {
    let type: Any.Type = PersonNameComponents.self
    _ = type
    r.record("compiled", true)
}
