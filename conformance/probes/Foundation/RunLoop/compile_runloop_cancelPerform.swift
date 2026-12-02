// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_cancelPerform(_ r: Recorder) {
    let f: (RunLoop) -> (Selector, Any, Any?) -> Void = RunLoop.cancelPerform(_:target:argument:)
    _ = f
    r.record("compiled", true)
}
