// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_main_method(_ r: Recorder) {
    let f: (Thread) -> () -> Void = Thread.main
    _ = f
    r.record("compiled", true)
}
