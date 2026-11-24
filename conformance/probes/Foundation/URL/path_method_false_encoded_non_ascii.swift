// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_path_method_false_encoded_non_ascii(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/caf%C3%A9") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.path(percentEncoded: false))
}
