// SPDX-License-Identifier: Apache-2.0
// Q16: maxConcurrentOperationCount set to -5, a negative number other than the default (may end
// the process), read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q16_max_count_negative(_ r: Recorder) {
    let queue = OperationQueue()
    r.record("default", OperationQueue.defaultMaxConcurrentOperationCount)
    queue.maxConcurrentOperationCount = -5
    r.record("read_back", queue.maxConcurrentOperationCount)
}
