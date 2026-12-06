// SPDX-License-Identifier: Apache-2.0
// T27 (may end the process): stackSize = 20000 (above 16384 and not a multiple of 4096) on a new unstarted
// Thread(block:): the value before the assignment, then the value read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t27_stacksize_20000(_ r: Recorder) {
    let t = Thread {}
    r.record("before", t.stackSize)
    t.stackSize = 20000
    r.record("read_back", t.stackSize)
}
