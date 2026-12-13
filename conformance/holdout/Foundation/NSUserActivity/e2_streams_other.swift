// SPDX-License-Identifier: Apache-2.0
// Streams: supportsContinuationStreams turned on and off.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e2_streams_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.supportsContinuationStreams = true
    a.supportsContinuationStreams = false
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
