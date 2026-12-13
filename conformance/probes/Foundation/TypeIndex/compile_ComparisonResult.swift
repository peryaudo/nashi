// SPDX-License-Identifier: Apache-2.0
// Compile probe of ComparisonResult: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ComparisonResult(_ r: Recorder) {
    let type: Any.Type = ComparisonResult.self
    _ = type
    r.record("compiled", true)
}
