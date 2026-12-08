// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_user_method_false_colon_in_password_other(_ r: Recorder) {
    guard let u = URL(string: "https://ab:cd:ef@example.org/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.user(percentEncoded: false))
}
