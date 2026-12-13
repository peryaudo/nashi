// SPDX-License-Identifier: Apache-2.0
// U-K3: persistentIdentifier read back, assigned as the type alias.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_persistent_identifier_set(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let id: NSUserActivityPersistentIdentifier = "item-42"
    a.persistentIdentifier = id
    r.record("id", a.persistentIdentifier)
}
