// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_k_string_policy(_ r: Recorder) {
    for raw in ["x", "", "Lax"] {
        r.record("raw_" + raw, HTTPCookieStringPolicy(rawValue: raw).rawValue)
    }
    r.record("lax", HTTPCookieStringPolicy.sameSiteLax.rawValue)
    r.record("strict", HTTPCookieStringPolicy.sameSiteStrict.rawValue)
}
