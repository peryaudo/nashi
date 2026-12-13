// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateError(_ r: Recorder) {
    let type: Any.Type = PredicateError.self
    _ = type
    r.record("compiled", true)
}
