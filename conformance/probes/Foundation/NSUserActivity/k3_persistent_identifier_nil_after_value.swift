// SPDX-License-Identifier: Apache-2.0
// U-K3: persistentIdentifier set to nil after a value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_persistent_identifier_nil_after_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.persistentIdentifier = "item-1"
    a.persistentIdentifier = nil
    r.record("id", a.persistentIdentifier)
}
