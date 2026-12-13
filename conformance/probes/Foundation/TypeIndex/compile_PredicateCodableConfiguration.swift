// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateCodableConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateCodableConfiguration(_ r: Recorder) {
    let type: Any.Type = PredicateCodableConfiguration.self
    _ = type
    r.record("compiled", true)
}
