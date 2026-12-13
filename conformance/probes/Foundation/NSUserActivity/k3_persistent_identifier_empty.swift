// SPDX-License-Identifier: Apache-2.0
// U-K3: persistentIdentifier set to an empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_persistent_identifier_empty(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.persistentIdentifier = ""
    r.record("id", a.persistentIdentifier)
}
