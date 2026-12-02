// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_userInfo(_ r: Recorder) {
    let path: KeyPath<Timer, Any?> = \Timer.userInfo
    _ = path
    r.record("compiled", true)
}
