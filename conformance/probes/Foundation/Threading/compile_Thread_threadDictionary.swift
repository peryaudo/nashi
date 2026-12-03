// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_threadDictionary(_ r: Recorder) {
    let path: KeyPath<Thread, NSMutableDictionary> = \Thread.threadDictionary
    _ = path
    r.record("compiled", true)
}
