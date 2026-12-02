// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_perform_inModes(_ r: Recorder) {
    let f: (RunLoop) -> ([RunLoop.Mode], @escaping @Sendable () -> Void) -> Void = RunLoop.perform(inModes:block:)
    _ = f
    r.record("compiled", true)
}
