// SPDX-License-Identifier: Apache-2.0
// U-K3: the two identifiers are stored separately.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_identifiers_independent(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.persistentIdentifier = "p"
    a.targetContentIdentifier = "t"
    r.record("persistent", a.persistentIdentifier)
    r.record("target", a.targetContentIdentifier)
    a.persistentIdentifier = nil
    r.record("target_after", a.targetContentIdentifier)
}
