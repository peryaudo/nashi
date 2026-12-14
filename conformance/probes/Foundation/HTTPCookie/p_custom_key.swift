// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_p_custom_key(_ r: Recorder) {
    let key = HTTPCookiePropertyKey("X-Probe")
    r.record("raw", key.rawValue)
    r.record("matches_labeled", key == HTTPCookiePropertyKey(rawValue: key.rawValue))
    r.record("matches_name", key == .name)
}
