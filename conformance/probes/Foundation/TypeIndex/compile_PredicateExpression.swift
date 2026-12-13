// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateExpression: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateExpression(_ r: Recorder) {
    func check<T: PredicateExpression>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
