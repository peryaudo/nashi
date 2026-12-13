// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_init_stores(_ r: Recorder) {
    let measurement = NSMeasurement(doubleValue: 2.5, unit: UnitLength.meters)
    r.record("value", measurement.doubleValue)
    r.record("identical", measurement.unit === UnitLength.meters)
}
