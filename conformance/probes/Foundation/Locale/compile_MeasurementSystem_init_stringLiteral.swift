// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_MeasurementSystem_init_stringLiteral(_ r: Recorder) {
    let f0: (String) -> Locale.MeasurementSystem = Locale.MeasurementSystem.init(stringLiteral:); _ = f0
    r.record("compiled", true)
}
