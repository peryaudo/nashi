// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_underlyingQueue(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<OperationQueue, DispatchQueue?> = \OperationQueue.underlyingQueue
    _ = path
    r.record("compiled", true)
}
