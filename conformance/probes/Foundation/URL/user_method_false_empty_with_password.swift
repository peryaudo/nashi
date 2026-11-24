// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_user_method_false_empty_with_password(_ r: Recorder) {
    guard let u = URL(string: "http://:secret@example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.user(percentEncoded: false))
}
