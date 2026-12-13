// SPDX-License-Identifier: Apache-2.0
// Compile probe of ContiguousBytes: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ContiguousBytes(_ r: Recorder) {
    let type: Any.Type = (any ContiguousBytes).self
    _ = type
    r.record("compiled", true)
}
