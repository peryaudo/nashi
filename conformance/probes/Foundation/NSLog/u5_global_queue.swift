// SPDX-License-Identifier: Apache-2.0
// U5: NSLog returns in a task of the global queue.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u5_global_queue(_ r: Recorder) {
    let done = DispatchSemaphore(value: 0)
    DispatchQueue.global().async {
        NSLog("from the global queue")
        done.signal()
    }
    done.wait()
    r.record("returned", true)
}
