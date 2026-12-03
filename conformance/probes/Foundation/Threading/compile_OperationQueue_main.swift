// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_main(_ r: Recorder) {
    let queue: OperationQueue = OperationQueue.main
    _ = queue
    r.record("compiled", true)
}
