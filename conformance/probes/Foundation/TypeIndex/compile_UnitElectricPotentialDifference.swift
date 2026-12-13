// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitElectricPotentialDifference: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitElectricPotentialDifference(_ r: Recorder) {
    let type: AnyObject.Type = UnitElectricPotentialDifference.self
    _ = type
    r.record("compiled", true)
}
