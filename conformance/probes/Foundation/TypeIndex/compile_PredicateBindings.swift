// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateBindings: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateBindings(_ r: Recorder) {
    let type: Any.Type = PredicateBindings.self
    _ = type
    r.record("compiled", true)
}
