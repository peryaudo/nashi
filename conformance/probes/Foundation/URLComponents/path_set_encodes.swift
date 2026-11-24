// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_set_encodes(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.path = "/a b/c?d#e%f"
    r.record("path", c.path)
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("string", c.string)
}
