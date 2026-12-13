// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_MeasurementSystem_measurementSystems(_ r: Recorder) {
    let v0: [Locale.MeasurementSystem] = Locale.MeasurementSystem.measurementSystems; _ = v0
    r.record("compiled", true)
}
