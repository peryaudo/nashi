// SPDX-License-Identifier: Apache-2.0
// T10: stackSize set on a new unstarted thread and read back, for 1048576, 524288 and 16384,
// the least that may be asked for; a value below it ends the process (memo, "Ended the
// process").
import Foundation
import ProbeKit

func probe_Foundation_Threading_t10_stacksize_set(_ r: Recorder) {
    func setAndRead(_ value: Int) -> Int {
        let t = Thread { }
        t.stackSize = value
        return t.stackSize
    }
    r.record("read_back", [1048576, 524288, 16384].map(setAndRead))
}
