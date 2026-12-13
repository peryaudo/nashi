// SPDX-License-Identifier: Apache-2.0
// U-E5: needsSave of a clean activity after each eligibility or stream flag.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e5_needs_save_clean_flags(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.needsSave = false
    a.isEligibleForHandoff = false
    r.record("handoff", a.needsSave)
    a.needsSave = false
    a.isEligibleForSearch = true
    r.record("search", a.needsSave)
    a.needsSave = false
    a.isEligibleForPublicIndexing = true
    r.record("public_indexing", a.needsSave)
    a.needsSave = false
    a.isEligibleForPrediction = true
    r.record("prediction", a.needsSave)
    a.needsSave = false
    a.supportsContinuationStreams = true
    r.record("streams", a.needsSave)
}
