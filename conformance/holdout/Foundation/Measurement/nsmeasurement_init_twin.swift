// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

private final class Echo: Unit, @unchecked Sendable {
    override func copy(with zone: NSZone? = nil) -> Any { Echo(symbol: symbol + symbol) }
}

func probe_Foundation_Measurement_nsmeasurement_init_twin(_ r: Recorder) {
    let measurement = NSMeasurement(doubleValue: -.infinity, unit: UnitDuration.hours)
    r.record("value", bits(measurement.doubleValue))
    r.record("identical", measurement.unit === UnitDuration.hours)
    let copier = Echo(symbol: "ee")
    let other = NSMeasurement(doubleValue: 6, unit: copier)
    r.record("copierIdentical", other.unit === copier)
    r.record("copierSymbol", other.unit.symbol)
}
