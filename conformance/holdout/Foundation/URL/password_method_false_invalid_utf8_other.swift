// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_password_method_false_invalid_utf8_other(_ r: Recorder) {
    guard let u = URL(string: "http://u:%C3%28@example.org/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.password(percentEncoded: false))
}
