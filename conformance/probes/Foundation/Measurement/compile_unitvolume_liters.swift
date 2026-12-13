// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitvolume_liters(_ r: Recorder) {
    let unit: UnitVolume = UnitVolume.liters
    _ = unit
    r.record("compiled", true)
}
