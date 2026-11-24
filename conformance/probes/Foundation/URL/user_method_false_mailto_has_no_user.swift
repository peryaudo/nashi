// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_user_method_false_mailto_has_no_user(_ r: Recorder) {
    guard let u = URL(string: "mailto:user@example.com") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.user(percentEncoded: false))
}
