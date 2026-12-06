// SPDX-License-Identifier: Apache-2.0
// T27: stackSize = 32768 (the multiple of 16384 next above it) on a new unstarted Thread(block:):
// the value before the assignment, then the value read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t27_stacksize_32768(_ r: Recorder) {
    let t = Thread {}
    r.record("before", t.stackSize)
    t.stackSize = 32768
    r.record("read_back", t.stackSize)
}
