// SPDX-License-Identifier: Apache-2.0
// U-E5: needsSave of a clean activity after setting persistentIdentifier.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e5_needs_save_clean_persistent_identifier(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.needsSave = false
    r.record("before", a.needsSave)
    a.persistentIdentifier = "p"
    r.record("needs_save", a.needsSave)
}
