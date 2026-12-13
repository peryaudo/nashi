// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_init_nan_payload(_ r: Recorder) {
    let inputs: [(String, UInt64)] = [("positive", 0x7ff8_0000_0000_0001), ("negative", 0xfff8_0000_0000_0abc)]
    for (name, pattern) in inputs {
        let measurement = NSMeasurement(doubleValue: Double(bitPattern: pattern), unit: UnitMass.grams)
        r.record(name, String(measurement.doubleValue.bitPattern, radix: 16))
    }
}
