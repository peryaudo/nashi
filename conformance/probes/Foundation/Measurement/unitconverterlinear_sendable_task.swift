// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var same = false
    var number = 0.0
}

private final class Holder: @unchecked Sendable {
    let converter: UnitConverterLinear
    init(_ converter: UnitConverterLinear) { self.converter = converter }
}

func probe_Foundation_Measurement_unitconverterlinear_sendable_task(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 2, constant: 3)
    let identity = ObjectIdentifier(converter)
    let holder = Holder(converter)
    let box = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        box.number = holder.converter.coefficient
        box.same = ObjectIdentifier(holder.converter) == identity
        done.signal()
    }
    r.record("done", done.wait(timeout: .now() + 0.5) == .success)
    r.record("coefficient", box.number)
    r.record("identical", box.same)
}
