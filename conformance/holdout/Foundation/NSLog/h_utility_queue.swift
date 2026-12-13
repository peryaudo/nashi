// SPDX-License-Identifier: Apache-2.0
// U5: a call from another quality of service.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_h_utility_queue(_ r: Recorder) {
    let done = DispatchSemaphore(value: 0)
    DispatchQueue.global(qos: .utility).async {
        NSLog("%@", "utility")
        done.signal()
    }
    done.wait()
    r.record("returned", true)
}
