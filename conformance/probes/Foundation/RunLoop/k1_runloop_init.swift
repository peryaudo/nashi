// SPDX-License-Identifier: Apache-2.0
// K1: whether `RunLoop()` builds (an initializer inherited from NSObject that no page lists), and
// whether the object it gives is the current loop.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_k1_runloop_init(_ r: Recorder) {
    let made = RunLoop()
    r.record("same_as_current", made === RunLoop.current)
    r.record("same_as_main", made === RunLoop.main)
}
