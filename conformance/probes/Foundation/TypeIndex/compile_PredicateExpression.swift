// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateExpression: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateExpression(_ r: Recorder) {
    let type: Any.Type = (any PredicateExpression).self
    _ = type
    r.record("compiled", true)
}
