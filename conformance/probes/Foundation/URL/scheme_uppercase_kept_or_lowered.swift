// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_scheme_uppercase_kept_or_lowered(_ r: Recorder) {
    guard let u = URL(string: "HTTPS://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.scheme)
}
