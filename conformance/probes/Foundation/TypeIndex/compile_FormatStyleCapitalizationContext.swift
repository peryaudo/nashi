// SPDX-License-Identifier: Apache-2.0
// Compile probe of FormatStyleCapitalizationContext: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FormatStyleCapitalizationContext(_ r: Recorder) {
    let type: Any.Type = FormatStyleCapitalizationContext.self
    _ = type
    r.record("compiled", true)
}
