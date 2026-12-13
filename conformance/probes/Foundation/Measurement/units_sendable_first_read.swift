// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    var text = ""
    var object: AnyObject?
    var number = 0.0
}

func probe_Foundation_Measurement_units_sendable_first_read(_ r: Recorder) {
    let first = Box()
    let second = Box()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        first.object = UnitMass.slugs
        done.signal()
    }
    Task.detached {
        second.object = UnitMass.slugs
        done.signal()
    }
    let one = done.wait(timeout: .now() + 0.4) == .success
    let two = done.wait(timeout: .now() + 0.4) == .success
    r.record("done", one && two)
    r.record("identical", first.object === second.object)
    r.record("matchesMain", first.object === UnitMass.slugs)
}
