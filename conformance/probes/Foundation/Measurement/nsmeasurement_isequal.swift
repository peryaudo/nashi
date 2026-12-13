// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_isequal(_ r: Recorder) {
    let first = NSMeasurement(doubleValue: 2, unit: UnitLength.meters)
    let second = NSMeasurement(doubleValue: 2, unit: UnitLength.meters)
    let other = NSMeasurement(doubleValue: 2, unit: UnitLength.kilometers)
    r.record("same", first.isEqual(second))
    r.record("sameHash", first.hash == second.hash)
    r.record("otherUnit", first.isEqual(other))
    r.record("converted", first.isEqual(NSMeasurement(doubleValue: 0.002, unit: UnitLength.kilometers)))
    let plain = NSMeasurement(doubleValue: 5, unit: Unit(symbol: "pts"))
    let samePlain = NSMeasurement(doubleValue: 5, unit: Unit(symbol: "pts"))
    r.record("plain", plain.isEqual(samePlain))
    r.record("plainHash", plain.hash == samePlain.hash)
}
