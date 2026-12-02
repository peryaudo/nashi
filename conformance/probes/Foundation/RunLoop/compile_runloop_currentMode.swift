// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_currentMode(_ r: Recorder) {
    let path: KeyPath<RunLoop, RunLoop.Mode?> = \RunLoop.currentMode
    _ = path
    r.record("compiled", true)
}
