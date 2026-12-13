// SPDX-License-Identifier: Apache-2.0
// U-E1: public indexing turned on and off.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e1_public_indexing_off_again(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "https://example.com/page")
    a.isEligibleForPublicIndexing = true
    a.isEligibleForPublicIndexing = false
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("search", a.isEligibleForSearch)
    r.record("handoff", a.isEligibleForHandoff)
}
