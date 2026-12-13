// SPDX-License-Identifier: Apache-2.0
// Whether NSMeasurement's hash of amounts near and beyond 2^64 wraps around, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_wide(_ r: Recorder) {
    let unit = UnitLength.meters
    let pairs: [(String, Double, Double)] = [
        ("twoTo32Zero", 0x1p32, 0.0),
        ("twoTo63Zero", 0x1p63, 0.0),
        ("belowZero", 0x1p64.nextDown, 0.0),
        ("belowGap", 0x1p64.nextDown, 2048.0),
        ("twoTo64Zero", 0x1p64, 0.0),
        ("twoTo64Opposite", 0x1p64, -0x1p64),
        ("aboveZero", 0x1p64.nextUp, 0.0),
        ("aboveGap", 0x1p64.nextUp, 4096.0),
        ("twoTo64TwoTo65", 0x1p64, 0x1p65),
        ("twoTo65Zero", 0x1p65, 0.0),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
