// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_current_other(_ r: Recorder) {
    let f: () -> OperationQueue? = { OperationQueue.current }
    _ = f
    r.record("compiled", true)
}
