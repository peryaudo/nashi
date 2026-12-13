// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitspeed_meterspersecond(_ r: Recorder) {
    let unit: UnitSpeed = UnitSpeed.metersPerSecond
    _ = unit
    r.record("compiled", true)
}
