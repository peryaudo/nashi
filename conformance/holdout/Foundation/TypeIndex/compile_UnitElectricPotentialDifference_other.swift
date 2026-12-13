// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitElectricPotentialDifference as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitElectricPotentialDifference_other(_ r: Recorder) {
    let type: Any.Type = UnitElectricPotentialDifference.self
    r.record("isType", type == type)
}
