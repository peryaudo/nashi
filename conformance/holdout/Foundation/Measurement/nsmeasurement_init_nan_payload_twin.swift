// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_init_nan_payload_twin(_ r: Recorder) {
    let inputs: [(String, UInt64)] = [("positive", 0x7ffc_0000_0000_1234), ("negative", 0xfff8_0000_0000_beef)]
    for (name, pattern) in inputs {
        let measurement = NSMeasurement(doubleValue: Double(bitPattern: pattern), unit: UnitDuration.seconds)
        r.record(name, String(measurement.doubleValue.bitPattern, radix: 16))
    }
}
