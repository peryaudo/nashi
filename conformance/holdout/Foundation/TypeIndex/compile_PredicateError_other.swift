// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateError as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateError_other(_ r: Recorder) {
    let type: Any.Type = PredicateError.self
    r.record("isType", type == type)
}
