// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_AttributedSubstring(_ r: Recorder) {
    let type: Any.Type = AttributedSubstring.self
    _ = type
    r.record("compiled", true)
}
