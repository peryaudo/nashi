// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_isFinished(_ r: Recorder) {
    let path: KeyPath<Thread, Bool> = \Thread.isFinished
    _ = path
    r.record("compiled", true)
}
