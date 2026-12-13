// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_MeasurementSystem_identifier(_ r: Recorder) {
    let p0: KeyPath<Locale.MeasurementSystem, String> = \Locale.MeasurementSystem.identifier; _ = p0
    r.record("compiled", true)
}
