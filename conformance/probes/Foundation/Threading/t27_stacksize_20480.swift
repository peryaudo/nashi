// SPDX-License-Identifier: Apache-2.0
// T27 (may end the process): stackSize = 20480 (above 16384, a multiple of 4096 and not of 16384)
// on a new unstarted Thread(block:): the value before the assignment, then the value read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t27_stacksize_20480(_ r: Recorder) {
    let t = Thread {}
    r.record("before", t.stackSize)
    t.stackSize = 20480
    r.record("read_back", t.stackSize)
}
