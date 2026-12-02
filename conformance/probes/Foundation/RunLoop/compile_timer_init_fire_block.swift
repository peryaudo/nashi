// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_init_fire_block(_ r: Recorder) {
    let f: (Date, TimeInterval, Bool, @escaping @Sendable (Timer) -> Void) -> Timer = Timer.init(fire:interval:repeats:block:)
    _ = f
    r.record("compiled", true)
}
