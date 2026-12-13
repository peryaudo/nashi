// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var object: AnyObject?
    var number = 0.0
}

func probe_Foundation_Measurement_unitconverterlinear_sendable_task(_ r: Recorder) {
    nonisolated(unsafe) let converter = UnitConverterLinear(coefficient: 2, constant: 3)
    let box = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        box.number = converter.coefficient
        box.object = converter
        done.signal()
    }
    r.record("done", done.wait(timeout: .now() + 0.5) == .success)
    r.record("coefficient", box.number)
    r.record("identical", box.object === converter)
}
