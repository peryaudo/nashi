// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_init_selector(_ r: Recorder) {
    let f: (TimeInterval, Any, Selector, Any?, Bool) -> Timer = Timer.init(timeInterval:target:selector:userInfo:repeats:)
    _ = f
    r.record("compiled", true)
}
