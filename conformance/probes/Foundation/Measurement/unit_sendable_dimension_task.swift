// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var object: AnyObject?
    var number = 0.0
}

func probe_Foundation_Measurement_unit_sendable_dimension_task(_ r: Recorder) {
    let unit = UnitLength(symbol: "hand", converter: UnitConverterLinear(coefficient: 0.1016))
    let box = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        box.text = unit.symbol
        box.number = unit.converter.baseUnitValue(fromValue: 10)
        done.signal()
    }
    r.record("done", done.wait(timeout: .now() + 0.5) == .success)
    r.record("symbol", box.text)
    r.record("meters", box.number)
}
