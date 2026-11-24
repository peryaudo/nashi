// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_set_brackets_and_other_ascii(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.path = "/[]{}|\\^`<>\""
    r.record("percentEncodedPath", c.percentEncodedPath)
}
