// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitenergy_joules(_ r: Recorder) {
    let unit: UnitEnergy = UnitEnergy.joules
    _ = unit
    r.record("compiled", true)
}
