// SPDX-License-Identifier: Apache-2.0
// U3: how often description is asked when one object is passed twice.
import Foundation
import ProbeKit

private final class Box: NSObject {
    var calls = 0
    override var description: String {
        calls += 1
        return "box"
    }
}

func probe_Foundation_NSLog_u3_twice(_ r: Recorder) {
    let box = Box()
    NSLog("%@ %@", box, box)
    r.record("calls", box.calls)
}
