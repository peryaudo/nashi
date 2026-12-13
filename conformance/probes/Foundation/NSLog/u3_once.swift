// SPDX-License-Identifier: Apache-2.0
// U3: how often description is asked for one %@ argument.
import Foundation
import ProbeKit

private final class Box: NSObject {
    var calls = 0
    override var description: String {
        calls += 1
        return "box"
    }
}

func probe_Foundation_NSLog_u3_once(_ r: Recorder) {
    let box = Box()
    NSLog("%@", box)
    r.record("calls", box.calls)
}
