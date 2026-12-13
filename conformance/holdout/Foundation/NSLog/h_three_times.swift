// SPDX-License-Identifier: Apache-2.0
// U3: one object for three %@ specifiers.
import Foundation
import ProbeKit

private final class Box: NSObject {
    var calls = 0
    override var description: String {
        calls += 1
        return "box"
    }
}

func probe_Foundation_NSLog_h_three_times(_ r: Recorder) {
    let box = Box()
    NSLog("%@-%@-%@", box, box, box)
    r.record("calls", box.calls)
}
