// SPDX-License-Identifier: Apache-2.0
// U-E1: public indexing turned on for an activity with a web URL and search on.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e1_public_indexing_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.webpageURL = URL(string: "https://sample.org/indexed")
    a.isEligibleForSearch = true
    a.isEligibleForPublicIndexing = true
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
