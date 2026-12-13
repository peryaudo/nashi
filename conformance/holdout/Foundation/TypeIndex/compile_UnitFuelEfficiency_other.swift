// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitFuelEfficiency as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitFuelEfficiency_other(_ r: Recorder) {
    let type: Any.Type = UnitFuelEfficiency.self
    r.record("isType", type == type)
}
