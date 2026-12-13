// SPDX-License-Identifier: Apache-2.0
// isEqual and hash of distinct NSMeasurements of NaNs, signed zeros and infinities, equal plain units.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_isequal_nonfinite_plain_units(_ r: Recorder) {
    let values: [(String, Double)] = [
        ("nan", .nan), ("negativeNan", -Double.nan), ("payloadNan", Double(nan: 1, signaling: false)),
        ("zero", 0.0), ("negativeZero", -0.0), ("infinity", .infinity), ("negativeInfinity", -.infinity),
    ]
    let firstUnit = Unit(symbol: "pts")
    let secondUnit = Unit(symbol: "pts")
    for (leftName, leftValue) in values {
        let left = NSMeasurement(doubleValue: leftValue, unit: firstUnit)
        r.record(leftName + ".self", left.isEqual(left))
        for (rightName, rightValue) in values {
            let right = NSMeasurement(doubleValue: rightValue, unit: secondUnit)
            r.record(leftName + "," + rightName + ".equal", left.isEqual(right))
            r.record(leftName + "," + rightName + ".sameHash", left.hash == right.hash)
        }
    }
}
