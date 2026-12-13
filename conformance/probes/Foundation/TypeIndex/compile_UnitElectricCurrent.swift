// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitElectricCurrent: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitElectricCurrent(_ r: Recorder) {
    let type: AnyObject.Type = UnitElectricCurrent.self
    _ = type
    r.record("compiled", true)
}
