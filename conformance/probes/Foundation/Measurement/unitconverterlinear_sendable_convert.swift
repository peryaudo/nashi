// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var object: AnyObject?
    var number = 0.0
}

func probe_Foundation_Measurement_unitconverterlinear_sendable_convert(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 4, constant: -2)
    let box = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        box.number = converter.value(fromBaseUnitValue: converter.baseUnitValue(fromValue: 7))
        done.signal()
    }
    r.record("done", done.wait(timeout: .now() + 0.5) == .success)
    r.record("roundTrip", box.number)
}
