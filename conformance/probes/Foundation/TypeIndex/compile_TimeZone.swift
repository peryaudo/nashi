// SPDX-License-Identifier: Apache-2.0
// Compile probe of TimeZone: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_TimeZone(_ r: Recorder) {
    let type: Any.Type = TimeZone.self
    _ = type
    r.record("compiled", true)
}
