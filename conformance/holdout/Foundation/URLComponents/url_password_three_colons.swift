// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_password_three_colons(_ r: Recorder) {
    guard let u = URL(string: "http://u:p:q:r@h/") else {
        r.record("parsed", false)
        return
    }
    r.record("user", u.user)
    r.record("password", u.password)
    r.record("absoluteString", u.absoluteString)
}
