// SPDX-License-Identifier: Apache-2.0
// U3: how often description is asked for one %@ argument of NSLogv.
import Foundation
import ProbeKit

private final class Box: NSObject {
    var calls = 0
    override var description: String {
        calls += 1
        return "box"
    }
}

func probe_Foundation_NSLog_u3_logv(_ r: Recorder) {
    let box = Box()
    withVaList([box]) { NSLogv("%@", $0) }
    r.record("calls", box.calls)
}
