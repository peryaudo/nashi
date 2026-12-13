// SPDX-License-Identifier: Apache-2.0
// U-K4: an expiration date before 1970.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k4_expiration_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.k")
    a.expirationDate = Date(timeIntervalSince1970: -86_400.25)
    r.record("date", a.expirationDate?.timeIntervalSince1970)
}
