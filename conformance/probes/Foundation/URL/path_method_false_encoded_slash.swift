// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_path_method_false_encoded_slash(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%2Fb/c") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.path(percentEncoded: false))
}
