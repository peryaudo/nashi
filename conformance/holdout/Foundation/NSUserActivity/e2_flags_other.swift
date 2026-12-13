// SPDX-License-Identifier: Apache-2.0
// U-E2: Handoff off with search and prediction on.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e2_flags_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.isEligibleForPrediction = true
    a.isEligibleForSearch = true
    a.isEligibleForHandoff = false
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
