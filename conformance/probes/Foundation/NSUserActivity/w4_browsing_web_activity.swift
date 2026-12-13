// SPDX-License-Identifier: Apache-2.0
// U-W4: an activity of the browsing type.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w4_browsing_web_activity(_ r: Recorder) {
    let a = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    r.record("matches", a.activityType == NSUserActivityTypeBrowsingWeb)
    r.record("webpage", a.webpageURL?.absoluteString)
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
