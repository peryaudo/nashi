// SPDX-License-Identifier: Apache-2.0
// U-K3: both identifiers.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_identifiers_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.k")
    a.targetContentIdentifier = "doc 9"
    a.persistentIdentifier = "ü-9"
    r.record("target", a.targetContentIdentifier)
    r.record("persistent", a.persistentIdentifier)
}
