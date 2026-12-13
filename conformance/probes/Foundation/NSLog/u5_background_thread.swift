// SPDX-License-Identifier: Apache-2.0
// U5: NSLog returns on a Thread that is not the main one.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u5_background_thread(_ r: Recorder) {
    let done = DispatchSemaphore(value: 0)
    Thread {
        NSLog("from a thread")
        done.signal()
    }.start()
    done.wait()
    r.record("returned", true)
}
