// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_AttributedString(_ r: Recorder) {
    let type: Any.Type = AttributedString.self
    _ = type
    r.record("compiled", true)
}
