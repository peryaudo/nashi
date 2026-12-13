// SPDX-License-Identifier: Apache-2.0
// Compile probe of DateComponents: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DateComponents(_ r: Recorder) {
    let type: Any.Type = DateComponents.self
    _ = type
    r.record("compiled", true)
}
