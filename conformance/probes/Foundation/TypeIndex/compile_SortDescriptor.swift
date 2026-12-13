// SPDX-License-Identifier: Apache-2.0
// Compile probe of SortDescriptor: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_SortDescriptor(_ r: Recorder) {
    let type: Any.Type = SortDescriptor<Int>.self
    _ = type
    r.record("compiled", true)
}
