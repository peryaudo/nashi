// SPDX-License-Identifier: Apache-2.0
// U-D0: the URLs, the expiration date and the delegate of a new activity.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_d0_defaults_urls_date_delegate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    r.record("webpage_url", a.webpageURL?.absoluteString)
    r.record("referrer_url", a.referrerURL?.absoluteString)
    r.record("expiration_date", a.expirationDate?.timeIntervalSince1970)
    r.record("delegate_nil", a.delegate == nil)
}
