// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitEnergy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitEnergy(_ r: Recorder) {
    let type: AnyObject.Type = UnitEnergy.self
    _ = type
    r.record("compiled", true)
}
