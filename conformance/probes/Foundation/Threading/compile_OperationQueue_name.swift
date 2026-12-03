// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_name(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<OperationQueue, String?> = \OperationQueue.name
    _ = path
    r.record("compiled", true)
}
