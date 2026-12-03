// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_isMainThread_class(_ r: Recorder) {
    let value: Bool = Thread.isMainThread
    _ = value
    r.record("compiled", true)
}
