// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitPressure: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitPressure(_ r: Recorder) {
    let type: AnyObject.Type = UnitPressure.self
    _ = type
    r.record("compiled", true)
}
