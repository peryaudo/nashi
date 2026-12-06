// SPDX-License-Identifier: Apache-2.0
// T25 (may end the process): stackSize = 8192 (below the 16 KiB least of the guide, a multiple of 4096) on a new unstarted
// Thread(block:): the value before the assignment, then the value read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t25_stacksize_8192(_ r: Recorder) {
    let t = Thread {}
    r.record("before", t.stackSize)
    t.stackSize = 8192
    r.record("read_back", t.stackSize)
}
