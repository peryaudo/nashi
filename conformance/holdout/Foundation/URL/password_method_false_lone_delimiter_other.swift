// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_password_method_false_lone_delimiter_other(_ r: Recorder) {
    guard let u = URL(string: "https://someone:@example.org/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.password(percentEncoded: false))
}
