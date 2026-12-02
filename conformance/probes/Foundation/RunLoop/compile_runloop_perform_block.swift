// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_perform_block(_ r: Recorder) {
    let f: (RunLoop) -> (@escaping @Sendable () -> Void) -> Void = RunLoop.perform(_:)
    _ = f
    r.record("compiled", true)
}
