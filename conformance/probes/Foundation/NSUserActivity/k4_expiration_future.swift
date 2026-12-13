// SPDX-License-Identifier: Apache-2.0
// U-K4: expirationDate set to a far future date.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k4_expiration_future(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.expirationDate = Date(timeIntervalSince1970: 4_000_000_000.5)
    r.record("date", a.expirationDate?.timeIntervalSince1970)
}
