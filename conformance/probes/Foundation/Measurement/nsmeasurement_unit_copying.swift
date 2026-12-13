// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Copier: Unit, @unchecked Sendable {
    override func copy(with zone: NSZone? = nil) -> Any { Copier(symbol: symbol + "-copy") }
}

func probe_Foundation_Measurement_nsmeasurement_unit_copying(_ r: Recorder) {
    let plain = Unit(symbol: "pts")
    let plainMeasurement = NSMeasurement(doubleValue: 1, unit: plain)
    r.record("plainIdentical", plainMeasurement.unit === plain)
    let copier = Copier(symbol: "cc")
    let measurement = NSMeasurement(doubleValue: 1, unit: copier)
    r.record("copierIdentical", measurement.unit === copier)
    r.record("copierSymbol", measurement.unit.symbol)
    r.record("secondReadSymbol", measurement.unit.symbol)
}
