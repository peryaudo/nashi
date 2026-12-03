// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_qualityOfService(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<OperationQueue, QualityOfService> = \OperationQueue.qualityOfService
    _ = path
    r.record("compiled", true)
}
