// SPDX-License-Identifier: Apache-2.0
// Streams: supportsContinuationStreams turned on.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e2_streams_on(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.supportsContinuationStreams = true
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
