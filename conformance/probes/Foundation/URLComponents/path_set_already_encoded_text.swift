// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_set_already_encoded_text(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.path = "/100%25"
    r.record("path", c.path)
    r.record("percentEncodedPath", c.percentEncodedPath)
}
