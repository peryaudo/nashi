// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_init_fireAt_selector(_ r: Recorder) {
    let f: (Date, TimeInterval, Any, Selector, Any?, Bool) -> Timer = Timer.init(fireAt:interval:target:selector:userInfo:repeats:)
    _ = f
    r.record("compiled", true)
}
