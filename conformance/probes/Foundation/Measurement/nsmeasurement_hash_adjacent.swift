// SPDX-License-Identifier: Apache-2.0
// Whether NSMeasurement's hash tells neighboring Double amounts apart, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_adjacent(_ r: Recorder) {
    let unit = UnitLength.meters
    let pairs: [(String, Double, Double)] = [
        ("oneUp", 1.0, 1.0.nextUp),
        ("oneDown", 1.0, 1.0.nextDown),
        ("halfUp", 0.5, 0.5.nextUp),
        ("millionUp", 1000000.0, 1000000.0.nextUp),
        ("integersApart", 0x1p53, 0x1p53.nextUp),
        ("largeUp", 0x1p62, 0x1p62.nextUp),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
