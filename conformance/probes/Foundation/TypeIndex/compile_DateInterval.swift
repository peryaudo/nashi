// SPDX-License-Identifier: Apache-2.0
// Compile probe of DateInterval: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DateInterval(_ r: Recorder) {
    let type: Any.Type = DateInterval.self
    _ = type
    r.record("compiled", true)
}
