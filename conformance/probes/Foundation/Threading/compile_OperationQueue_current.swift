// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_current(_ r: Recorder) {
    let queue: OperationQueue? = OperationQueue.current
    _ = queue
    r.record("compiled", true)
}
