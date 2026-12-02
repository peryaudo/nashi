// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_tolerance(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Timer, TimeInterval> = \Timer.tolerance
    _ = path
    r.record("compiled", true)
}
