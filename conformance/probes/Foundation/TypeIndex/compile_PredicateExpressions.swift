// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateExpressions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateExpressions(_ r: Recorder) {
    let type: Any.Type = PredicateExpressions.self
    _ = type
    r.record("compiled", true)
}
