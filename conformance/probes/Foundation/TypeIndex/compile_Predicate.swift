// SPDX-License-Identifier: Apache-2.0
// Compile probe of Predicate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Predicate(_ r: Recorder) {
    let type: Any.Type = Predicate<Int>.self
    _ = type
    r.record("compiled", true)
}
