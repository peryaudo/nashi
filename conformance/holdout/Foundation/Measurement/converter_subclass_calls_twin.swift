// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CallLog: @unchecked Sendable {
    var calls: [String] = []
}

private final class LoggingConverter: UnitConverter, @unchecked Sendable {
    let name: String
    let factor: Double
    let log: CallLog
    init(name: String, factor: Double, log: CallLog) {
        self.name = name
        self.factor = factor
        self.log = log
        super.init()
    }
    override func baseUnitValue(fromValue value: Double) -> Double {
        log.calls.append("\(name).baseUnitValue \(value)")
        return value * factor
    }
    override func value(fromBaseUnitValue baseUnitValue: Double) -> Double {
        log.calls.append("\(name).value \(baseUnitValue)")
        return baseUnitValue / factor
    }
}

func probe_Foundation_Measurement_converter_subclass_calls_twin(_ r: Recorder) {
    let log = CallLog()
    let c = UnitMass(symbol: "c", converter: LoggingConverter(name: "c", factor: 4, log: log))
    let d = UnitMass(symbol: "d", converter: LoggingConverter(name: "d", factor: 8, log: log))
    r.record("value", Measurement(value: 6, unit: c).converted(to: d).value)
    r.record("calls", log.calls)
    log.calls = []
    r.record("fromBase", Measurement(value: 12, unit: UnitMass.kilograms).converted(to: c).value)
    r.record("fromBase.calls", log.calls)
    log.calls = []
    r.record("less", Measurement(value: 1, unit: c) < Measurement(value: 1, unit: d))
    r.record("less.calls", log.calls)
}
