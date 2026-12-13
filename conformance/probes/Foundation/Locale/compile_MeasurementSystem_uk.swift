// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_MeasurementSystem_uk(_ r: Recorder) {
    let v0: Locale.MeasurementSystem = Locale.MeasurementSystem.uk; _ = v0
    r.record("compiled", true)
}
