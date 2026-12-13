// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitFrequency: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitFrequency(_ r: Recorder) {
    let type: AnyObject.Type = UnitFrequency.self
    _ = type
    r.record("compiled", true)
}
