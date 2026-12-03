// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_threadPriority_instance(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Thread, Double> = \Thread.threadPriority
    _ = path
    r.record("compiled", true)
}
