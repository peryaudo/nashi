// SPDX-License-Identifier: Apache-2.0
// Q15: maxConcurrentOperationCount set to 2, to 0 and to defaultMaxConcurrentOperationCount reads
// back each value.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q15_max_count_roundtrip_other(_ r: Recorder) {
    let queue = OperationQueue()
    var read: [Int] = []
    queue.maxConcurrentOperationCount = 2
    read.append(queue.maxConcurrentOperationCount)
    queue.maxConcurrentOperationCount = 0
    read.append(queue.maxConcurrentOperationCount)
    queue.maxConcurrentOperationCount = OperationQueue.defaultMaxConcurrentOperationCount
    r.record("read_back", read)
    r.record("default_read_back", queue.maxConcurrentOperationCount == OperationQueue.defaultMaxConcurrentOperationCount)
}
