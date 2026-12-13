// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_measurementSystem(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, Locale.MeasurementSystem?> = \Locale.Components.measurementSystem; _ = p0
    r.record("compiled", true)
}
