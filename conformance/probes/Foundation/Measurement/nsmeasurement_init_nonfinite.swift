// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_nsmeasurement_init_nonfinite(_ r: Recorder) {
    let inputs: [(String, Double)] = [("negativeZero", -0.0), ("nan", .nan), ("infinity", .infinity), ("tiny", .leastNonzeroMagnitude)]
    for (name, x) in inputs {
        r.record(name, bits(NSMeasurement(doubleValue: x, unit: UnitMass.grams).doubleValue))
    }
}
