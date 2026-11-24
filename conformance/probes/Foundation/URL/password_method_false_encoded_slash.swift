// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_password_method_false_encoded_slash(_ r: Recorder) {
    guard let u = URL(string: "http://u:p%2Fq@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.password(percentEncoded: false))
}
