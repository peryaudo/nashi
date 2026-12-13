// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_copy_fields(_ r: Recorder) {
    let original = NSMeasurement(doubleValue: -8.5, unit: UnitMass.pounds)
    let copy = original.copy() as? NSMeasurement
    r.record("value", copy?.doubleValue)
    r.record("symbol", copy?.unit.symbol)
    r.record("unitIdentical", copy.map { $0.unit === original.unit })
}
