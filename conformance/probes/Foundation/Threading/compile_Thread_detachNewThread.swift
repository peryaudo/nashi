// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_detachNewThread(_ r: Recorder) {
    let f: (@escaping @Sendable () -> Void) -> Void = Thread.detachNewThread(_:)
    _ = f
    r.record("compiled", true)
}
