// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_fireDate(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Timer, Date> = \Timer.fireDate
    _ = path
    r.record("compiled", true)
}
