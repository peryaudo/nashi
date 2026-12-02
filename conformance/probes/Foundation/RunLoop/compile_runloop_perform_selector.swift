// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_perform_selector(_ r: Recorder) {
    let f: (RunLoop) -> (Selector, Any, Any?, Int, [RunLoop.Mode]) -> Void = RunLoop.perform(_:target:argument:order:modes:)
    _ = f
    r.record("compiled", true)
}
