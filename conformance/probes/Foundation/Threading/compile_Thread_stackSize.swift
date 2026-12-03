// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_stackSize(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Thread, Int> = \Thread.stackSize
    _ = path
    r.record("compiled", true)
}
