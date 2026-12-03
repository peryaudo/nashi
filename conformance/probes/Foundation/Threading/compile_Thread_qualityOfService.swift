// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_qualityOfService(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Thread, QualityOfService> = \Thread.qualityOfService
    _ = path
    r.record("compiled", true)
}
