// SPDX-License-Identifier: Apache-2.0
// Q16: maxConcurrentOperationCount set to the negative number nearest to one that ends the
// process (memo, "Ended the process"): defaultMaxConcurrentOperationCount itself, after the
// queue was set to 1, read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q16_max_count_negative(_ r: Recorder) {
    let queue = OperationQueue()
    let value = OperationQueue.defaultMaxConcurrentOperationCount
    r.record("default", value)
    queue.maxConcurrentOperationCount = 1
    queue.maxConcurrentOperationCount = value
    r.record("read_back", queue.maxConcurrentOperationCount)
}
