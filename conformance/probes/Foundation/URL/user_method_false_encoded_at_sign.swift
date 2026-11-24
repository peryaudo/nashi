// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_user_method_false_encoded_at_sign(_ r: Recorder) {
    guard let u = URL(string: "http://a%40b@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.user(percentEncoded: false))
}
