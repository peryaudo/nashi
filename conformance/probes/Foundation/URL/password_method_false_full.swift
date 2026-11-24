// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_password_method_false_full(_ r: Recorder) {
    guard let u = URL(string: "https://us%20er:pa%3Ass@example.com:8443/p%20a/t%2Fh;v=1?q=a%20b&r=%26#fr%20ag%2F") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.password(percentEncoded: false))
}
