// SPDX-License-Identifier: Apache-2.0
// U-K4: expirationDate set to 1970-01-01.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k4_expiration_epoch(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.expirationDate = Date(timeIntervalSince1970: 0)
    r.record("date", a.expirationDate?.timeIntervalSince1970)
}
