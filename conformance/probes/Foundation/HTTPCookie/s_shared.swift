// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_shared(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    r.record("same_instance", storage === HTTPCookieStorage.shared)
    r.record("policy", storage.cookieAcceptPolicy.rawValue)
}
