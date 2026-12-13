// SPDX-License-Identifier: Apache-2.0
// Streams: supportsContinuationStreams turned on and off while current.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e2_streams_changed_while_current(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    a.supportsContinuationStreams = true
    r.record("on", a.supportsContinuationStreams)
    a.supportsContinuationStreams = false
    r.record("off", a.supportsContinuationStreams)
    a.invalidate()
}
