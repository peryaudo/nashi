// SPDX-License-Identifier: Apache-2.0
// U-E2: prediction turned on and off.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e2_prediction_off_again(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.isEligibleForPrediction = true
    a.isEligibleForPrediction = false
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
