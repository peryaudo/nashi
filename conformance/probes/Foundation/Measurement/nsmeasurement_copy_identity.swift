// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_copy_identity(_ r: Recorder) {
    let m = NSMeasurement(doubleValue: 4, unit: UnitLength.meters)
    let c = m.copy() as AnyObject
    r.record("same", c === m)
    r.record("value", (c as? NSMeasurement)?.doubleValue ?? -1)
}
