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

func probe_Foundation_Measurement_converter_subclass_calls(_ r: Recorder) {
    let log = CallLog()
    let a = UnitLength(symbol: "a", converter: LoggingConverter(name: "a", factor: 2, log: log))
    let b = UnitLength(symbol: "b", converter: LoggingConverter(name: "b", factor: 5, log: log))
    let toB = Measurement(value: 2, unit: a).converted(to: b)
    r.record("toB.value", toB.value)
    r.record("toB.calls", log.calls)
    log.calls = []
    let toMeters = Measurement(value: 2, unit: a).converted(to: UnitLength.meters)
    r.record("toMeters.value", toMeters.value)
    r.record("toMeters.calls", log.calls)
    log.calls = []
    let fromMeters = Measurement(value: 20, unit: UnitLength.meters).converted(to: b)
    r.record("fromMeters.value", fromMeters.value)
    r.record("fromMeters.calls", log.calls)
    log.calls = []
    r.record("less", Measurement(value: 2, unit: a) < Measurement(value: 2, unit: b))
    r.record("less.calls", log.calls)
    log.calls = []
    r.record("equal", Measurement(value: 2, unit: a) == Measurement(value: 2, unit: b))
    r.record("equal.calls", log.calls)
}
