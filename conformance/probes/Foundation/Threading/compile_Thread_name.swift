// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_name(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Thread, String?> = \Thread.name
    _ = path
    r.record("compiled", true)
}
