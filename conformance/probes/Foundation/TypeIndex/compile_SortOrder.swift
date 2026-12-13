// SPDX-License-Identifier: Apache-2.0
// Compile probe of SortOrder: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_SortOrder(_ r: Recorder) {
    let type: Any.Type = SortOrder.self
    _ = type
    r.record("compiled", true)
}
