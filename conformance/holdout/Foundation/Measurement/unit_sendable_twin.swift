// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var object: AnyObject?
    var number = 0.0
}

func probe_Foundation_Measurement_unit_sendable_twin(_ r: Recorder) {
    let unit = UnitMass(symbol: "bag", converter: UnitConverterLinear(coefficient: 22.5))
    let converter = UnitConverterLinear(coefficient: 6, constant: 2)
    let box = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        box.text = unit.symbol
        box.object = UnitLength.fathoms
        box.number = converter.baseUnitValue(fromValue: 3)
        done.signal()
    }
    r.record("done", done.wait(timeout: .now() + 0.5) == .success)
    r.record("symbol", box.text)
    r.record("sameUnit", box.object === UnitLength.fathoms)
    r.record("number", box.number)
}
