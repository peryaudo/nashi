// SPDX-License-Identifier: Apache-2.0
// Compile probe of StandardPredicateExpression: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_StandardPredicateExpression(_ r: Recorder) {
    let type: Any.Type = (any StandardPredicateExpression).self
    _ = type
    r.record("compiled", true)
}
