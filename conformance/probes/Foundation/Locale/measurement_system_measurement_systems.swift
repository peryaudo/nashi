// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_measurement_system_measurement_systems(_ r: Recorder) {
    r.record("list", Locale.MeasurementSystem.measurementSystems.map { $0.identifier })
}
