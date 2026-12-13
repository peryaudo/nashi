// SPDX-License-Identifier: Apache-2.0
// Compile probe of Published: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Published(_ r: Recorder) {
    let type: Any.Type = Published<Int>.self
    _ = type
    r.record("compiled", true)
}
