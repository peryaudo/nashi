// SPDX-License-Identifier: Apache-2.0
// T26 (may end the process): stackSize = 12288 (the multiple of 4096 next below 16384) on a new unstarted
// Thread(block:): the value before the assignment, then the value read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t26_stacksize_12288(_ r: Recorder) {
    let t = Thread {}
    r.record("before", t.stackSize)
    t.stackSize = 12288
    r.record("read_back", t.stackSize)
}
