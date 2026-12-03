// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_exit(_ r: Recorder) {
    let f: () -> Void = Thread.exit
    _ = f
    r.record("compiled", true)
}
