// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitConcentrationMass: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitConcentrationMass(_ r: Recorder) {
    let type: AnyObject.Type = UnitConcentrationMass.self
    _ = type
    r.record("compiled", true)
}
