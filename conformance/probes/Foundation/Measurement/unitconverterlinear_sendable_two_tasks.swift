// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var object: AnyObject?
    var number = 0.0
}

private final class Holder: @unchecked Sendable {
    let converter: UnitConverterLinear
    init(_ converter: UnitConverterLinear) { self.converter = converter }
}

func probe_Foundation_Measurement_unitconverterlinear_sendable_two_tasks(_ r: Recorder) {
    let holder = Holder(UnitConverterLinear(coefficient: 5, constant: 1))
    let first = Box()
    let second = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        first.number = holder.converter.baseUnitValue(fromValue: 2)
        done.signal()
    }
    Task.detached {
        second.number = holder.converter.value(fromBaseUnitValue: 11)
        done.signal()
    }
    let one = done.wait(timeout: .now() + 0.4) == .success
    let two = done.wait(timeout: .now() + 0.4) == .success
    r.record("done", one && two)
    r.record("toBase", first.number)
    r.record("fromBase", second.number)
}
