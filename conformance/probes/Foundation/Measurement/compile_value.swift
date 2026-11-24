// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_value(_ r: Recorder) {
    let path: WritableKeyPath<Measurement<UnitLength>, Double> = \Measurement<UnitLength>.value
    _ = path
    r.record("compiled", true)
}
