// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_invalidate(_ r: Recorder) {
    let f: (Timer) -> () -> Void = Timer.invalidate
    _ = f
    r.record("compiled", true)
}
