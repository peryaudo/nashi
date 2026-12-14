// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_n_names(_ r: Recorder) {
    r.record("cookies", Notification.Name.NSHTTPCookieManagerCookiesChanged.rawValue)
    r.record("policy", Notification.Name.NSHTTPCookieManagerAcceptPolicyChanged.rawValue)
}
