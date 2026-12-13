// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitpressure_newtonspermeterssquared(_ r: Recorder) {
    let unit: UnitPressure = UnitPressure.newtonsPerMetersSquared
    _ = unit
    r.record("compiled", true)
}
