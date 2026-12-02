// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_cancelPerformSelectors(_ r: Recorder) {
    let f: (RunLoop) -> (Any) -> Void = RunLoop.cancelPerformSelectors(withTarget:)
    _ = f
    r.record("compiled", true)
}
