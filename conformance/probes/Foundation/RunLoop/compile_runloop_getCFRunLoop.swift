// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_getCFRunLoop(_ r: Recorder) {
    let f: (RunLoop) -> () -> CFRunLoop = RunLoop.getCFRunLoop
    _ = f
    r.record("compiled", true)
}
