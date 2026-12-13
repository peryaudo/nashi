// SPDX-License-Identifier: Apache-2.0
// Compile probe of StandardPredicateExpression: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_StandardPredicateExpression(_ r: Recorder) {
    func check<T: StandardPredicateExpression>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
