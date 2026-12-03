// SPDX-License-Identifier: Apache-2.0
// T10: stackSize set on a new unstarted thread and read back, for 2097152, 20000, 12288, 0.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t10_stacksize_set_other(_ r: Recorder) {
    func setAndRead(_ value: Int) -> Int {
        let t = Thread { }
        t.stackSize = value
        return t.stackSize
    }
    r.record("read_back", [2097152, 20000, 12288, 0].map(setAndRead))
}
