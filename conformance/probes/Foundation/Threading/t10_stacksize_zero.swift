// SPDX-License-Identifier: Apache-2.0
// T10: stackSize set to 0 on a new unstarted thread (may end the process): the value read
// before the set is recorded first, then the value read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t10_stacksize_zero(_ r: Recorder) {
    let t = Thread { }
    r.record("before", t.stackSize)
    t.stackSize = 0
    r.record("read_back", t.stackSize)
}
