// SPDX-License-Identifier: Apache-2.0
// U-E5: needsSave of a clean activity after setting expirationDate.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e5_needs_save_clean_expiration(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.needsSave = false
    r.record("before", a.needsSave)
    a.expirationDate = Date(timeIntervalSince1970: 4_000_000_000)
    r.record("needs_save", a.needsSave)
}
