// SPDX-License-Identifier: Apache-2.0
// U-D0: needsSave and the five Booleans of a new activity.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_d0_defaults_flags(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
    r.record("needs_save", a.needsSave)
}
