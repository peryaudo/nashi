// SPDX-License-Identifier: Apache-2.0
// Compile probe of PresentationIntent: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PresentationIntent(_ r: Recorder) {
    let type: Any.Type = PresentationIntent.self
    _ = type
    r.record("compiled", true)
}
