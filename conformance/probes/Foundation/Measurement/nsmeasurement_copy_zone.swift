// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_copy_zone(_ r: Recorder) {
    let measurement = NSMeasurement(doubleValue: 3, unit: UnitDuration.minutes)
    r.record("zone", (measurement.copy(with: nil) as AnyObject) === measurement)
}
