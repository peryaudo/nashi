// SPDX-License-Identifier: Apache-2.0
// Compile probe of Expression: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Expression(_ r: Recorder) {
    let type: Any.Type = Expression<Int, Int>.self
    _ = type
    r.record("compiled", true)
}
