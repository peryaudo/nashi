// SPDX-License-Identifier: Apache-2.0
// U5: NSLogv returns in a task of the global queue.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u5_global_queue_logv(_ r: Recorder) {
    let done = DispatchSemaphore(value: 0)
    DispatchQueue.global().async {
        _ = withVaList([Int32(5)]) { NSLogv("%d", $0) }
        done.signal()
    }
    done.wait()
    r.record("returned", true)
}
