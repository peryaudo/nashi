// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_path_method_false_semicolon_parameters(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a;p=1/b;q") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.path(percentEncoded: false))
}
