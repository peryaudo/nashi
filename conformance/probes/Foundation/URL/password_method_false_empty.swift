// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_password_method_false_empty(_ r: Recorder) {
    guard let u = URL(string: "scheme://:@/?#") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.password(percentEncoded: false))
}
