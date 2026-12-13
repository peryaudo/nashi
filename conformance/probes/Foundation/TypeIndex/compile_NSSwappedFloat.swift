// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwappedFloat: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwappedFloat(_ r: Recorder) {
    let type: Any.Type = NSSwappedFloat.self
    _ = type
    r.record("compiled", true)
}
