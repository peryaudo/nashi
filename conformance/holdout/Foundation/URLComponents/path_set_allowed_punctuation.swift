// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_set_allowed_punctuation(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.path = "/-._~!$&'()*+,=:@"
    r.record("percentEncodedPath", c.percentEncodedPath)
}
