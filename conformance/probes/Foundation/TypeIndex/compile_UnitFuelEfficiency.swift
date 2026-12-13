// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitFuelEfficiency: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitFuelEfficiency(_ r: Recorder) {
    let type: AnyObject.Type = UnitFuelEfficiency.self
    _ = type
    r.record("compiled", true)
}
