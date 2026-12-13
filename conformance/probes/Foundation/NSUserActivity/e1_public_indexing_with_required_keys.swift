// SPDX-License-Identifier: Apache-2.0
// U-E1: public indexing turned on after required keys are set.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e1_public_indexing_with_required_keys(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["id": 3]
    a.requiredUserInfoKeys = ["id"]
    a.isEligibleForPublicIndexing = true
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("search", a.isEligibleForSearch)
    r.record("handoff", a.isEligibleForHandoff)
}
