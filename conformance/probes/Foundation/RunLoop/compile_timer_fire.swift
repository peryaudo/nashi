// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_fire(_ r: Recorder) {
    let f: (Timer) -> () -> Void = Timer.fire
    _ = f
    r.record("compiled", true)
}
