// SPDX-License-Identifier: Apache-2.0
// A4: performActivity has run the block once, on the calling thread, when it returns.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a4_perform_sync(_ r: Recorder) {
    var count = 0
    var onMain = false
    ProcessInfo.processInfo.performActivity(options: [], reason: "probe") {
        count += 1
        onMain = Thread.isMainThread
    }
    r.record("count", count)
    r.record("same_thread", onMain == Thread.isMainThread)
}
