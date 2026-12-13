// SPDX-License-Identifier: Apache-2.0
// Compile probe of ObservableObject: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ObservableObject(_ r: Recorder) {
    let type: Any.Type = (any ObservableObject).self
    _ = type
    r.record("compiled", true)
}
