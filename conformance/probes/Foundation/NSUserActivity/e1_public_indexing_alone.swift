// SPDX-License-Identifier: Apache-2.0
// U-E1: public indexing turned on with no web URL and no required keys.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e1_public_indexing_alone(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.isEligibleForPublicIndexing = true
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("search", a.isEligibleForSearch)
    r.record("handoff", a.isEligibleForHandoff)
}
