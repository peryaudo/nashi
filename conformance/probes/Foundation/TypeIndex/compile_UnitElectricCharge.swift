// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitElectricCharge: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitElectricCharge(_ r: Recorder) {
    let type: AnyObject.Type = UnitElectricCharge.self
    _ = type
    r.record("compiled", true)
}
