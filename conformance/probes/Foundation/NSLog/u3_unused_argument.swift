// SPDX-License-Identifier: Apache-2.0
// U3: whether description is asked for an argument that no specifier takes.
import Foundation
import ProbeKit

private final class Box: NSObject {
    var calls = 0
    override var description: String {
        calls += 1
        return "box"
    }
}

func probe_Foundation_NSLog_u3_unused_argument(_ r: Recorder) {
    let box = Box()
    NSLog("no specifier", box)
    r.record("calls", box.calls)
}
