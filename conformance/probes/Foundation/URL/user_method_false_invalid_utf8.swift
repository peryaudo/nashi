// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_user_method_false_invalid_utf8(_ r: Recorder) {
    guard let u = URL(string: "http://%FFu@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.user(percentEncoded: false))
}
